package upload

import (
	"bytes"
	"context"
	"io"
	"mime/multipart"
	"net/http/httptest"
	"net/textproto"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"log/slog"
)

// makeFileHeader builds a *multipart.FileHeader containing one file field named
// "file" with the given filename and content, by parsing a real multipart body.
func makeFileHeader(t *testing.T, filename, content string) *multipart.FileHeader {
	t.Helper()
	body := &bytes.Buffer{}
	w := multipart.NewWriter(body)
	h := make(textproto.MIMEHeader)
	h.Set("Content-Disposition", `form-data; name="file"; filename="`+filename+`"`)
	h.Set("Content-Type", "application/octet-stream")
	part, err := w.CreatePart(h)
	require.NoError(t, err)
	_, err = io.Copy(part, strings.NewReader(content))
	require.NoError(t, err)
	require.NoError(t, w.Close())

	req := httptest.NewRequest("POST", "/", body)
	req.Header.Set("Content-Type", w.FormDataContentType())
	_, fh, err := req.FormFile("file")
	require.NoError(t, err)
	return fh
}

// TestService_Upload_ReturnsCleanWebPath (修复问题10): the returned relative
// web path must be clean — no "/./uploads/..." prefix, no leading "./", and
// must use path.Join semantics so it can be served directly by the static
// file handler mapped to /uploads/*.
func TestService_Upload_ReturnsCleanWebPath(t *testing.T) {
	tmp := t.TempDir()
	storage := NewLocalDiskStorage(tmp, slog.Default())
	svc := NewService(storage, Config{UploadDir: tmp, BaseURL: "", URLSecret: "test-secret", URLTTL: time.Hour})

	header := makeFileHeader(t, "kitty.jpg", "image-bytes")
	relPath, err := svc.Upload(context.Background(), 42, CategoryAvatar, "abc-uuid", header)
	require.NoError(t, err)

	// Must start with "/uploads/" and never contain "/./" or "//".
	parsed, err := url.Parse(relPath)
	require.NoError(t, err)
	webPath := parsed.Path
	assert.True(t, strings.HasPrefix(webPath, "/uploads/"), "relPath=%q", relPath)
	assert.NotContains(t, webPath, "/./")
	assert.NotContains(t, webPath, "//")
	assert.NotContains(t, webPath, "..")
	assert.True(t, strings.HasSuffix(webPath, "avt/42/abc-uuid.jpg"), "webPath=%q", webPath)

	// exp and sig are present and the signature verifies.
	q := parsed.Query()
	assert.NotEmpty(t, q.Get("exp"))
	assert.True(t, httpserver.VerifySignedPath("test-secret", webPath, q.Get("exp"), q.Get("sig")))

	// The on-disk file lives under <uploadDir>/avt/42/abc-uuid.jpg.
	expectedDisk := filepath.Join(tmp, "avt", "42", "abc-uuid.jpg")
	_, err = os.Stat(expectedDisk)
	assert.NoError(t, err, "expected file at %s", expectedDisk)
}

// TestService_Upload_OverwritesExistingUUID: when a uuid is provided, a second
// upload with the same uuid overwrites the first file (覆盖语义).
func TestService_Upload_OverwritesExistingUUID(t *testing.T) {
	tmp := t.TempDir()
	storage := NewLocalDiskStorage(tmp, slog.Default())
	svc := NewService(storage, Config{UploadDir: tmp, BaseURL: "", URLSecret: "test-secret", URLTTL: time.Hour})

	const uuid = "same-uuid"
	h1 := makeFileHeader(t, "first.jpg", "first-bytes")
	_, err := svc.Upload(context.Background(), 7, CategoryLostPet, uuid, h1)
	require.NoError(t, err)

	h2 := makeFileHeader(t, "second.jpg", "second-bytes")
	_, err = svc.Upload(context.Background(), 7, CategoryLostPet, uuid, h2)
	require.NoError(t, err)

	// On disk only one file for that uuid exists.
	diskPath := filepath.Join(tmp, "lostpet", "7", uuid+".jpg")
	got, err := os.ReadFile(diskPath)
	require.NoError(t, err)
	assert.Equal(t, "second-bytes", string(got), "second upload must overwrite the first")
}

// TestService_Upload_GeneratesUUIDWhenEmpty: when uuid is empty, the service
// generates one and the file lands on disk.
func TestService_Upload_GeneratesUUIDWhenEmpty(t *testing.T) {
	tmp := t.TempDir()
	storage := NewLocalDiskStorage(tmp, slog.Default())
	svc := NewService(storage, Config{UploadDir: tmp, BaseURL: "", URLSecret: "test-secret", URLTTL: time.Hour})

	header := makeFileHeader(t, "pic.jpg", "data")
	relPath, err := svc.Upload(context.Background(), 5, CategoryAvatar, "", header)
	require.NoError(t, err)
	assert.NotEqual(t, "", relPath)
	// The generated filename is a uuid + extension; ensure exactly one file.
	files, err := os.ReadDir(filepath.Join(tmp, "avt", "5"))
	require.NoError(t, err)
	assert.Len(t, files, 1)
}

// TestLocalDiskStorage_RejectsPathTraversal: a subDir or filename with ".."
// must be rejected so an attacker cannot escape the upload root (修复问题10).
func TestLocalDiskStorage_RejectsPathTraversal(t *testing.T) {
	tmp := t.TempDir()
	storage := NewLocalDiskStorage(tmp, slog.Default())

	// Traversal in subDir.
	_, err := storage.Save(context.Background(), "../escape", "x.jpg", strings.NewReader("evil"))
	assert.Error(t, err)

	// Traversal in filename.
	_, err = storage.Save(context.Background(), "avt/9", "../../etc/passwd", strings.NewReader("evil"))
	assert.Error(t, err)

	// Absolute subDir.
	_, err = storage.Save(context.Background(), "/etc", "x.jpg", strings.NewReader("evil"))
	assert.Error(t, err)
}

// TestAbsoluteURL: helper composes the full URL when a base URL is configured,
// otherwise returns the clean relative path.
func TestAbsoluteURL(t *testing.T) {
	assert.Equal(t, "/uploads/avt/1/a.jpg", AbsoluteURL("", "/uploads/avt/1/a.jpg"))
	assert.Equal(t, "https://res.example.com/uploads/avt/1/a.jpg", AbsoluteURL("https://res.example.com/", "/uploads/avt/1/a.jpg"))
	assert.Equal(t, "https://res.example.com/uploads/avt/1/a.jpg", AbsoluteURL("https://res.example.com", "/uploads/avt/1/a.jpg"))
}

// TestService_Upload_StableCapabilityURL: TTL=0 issues a URL that does not expire.
func TestService_Upload_StableCapabilityURL(t *testing.T) {
	tmp := t.TempDir()
	storage := NewLocalDiskStorage(tmp, slog.Default())
	svc := NewService(storage, Config{UploadDir: tmp, BaseURL: "",
		URLSecret: "stable-secret", URLTTL: 0})

	header := makeFileHeader(t, "stable.jpg", "bytes")
	raw, err := svc.Upload(context.Background(), 9, CategoryAvatar, "stable-uuid", header)
	require.NoError(t, err)
	parsed, err := url.Parse(raw)
	require.NoError(t, err)
	assert.Equal(t, "0", parsed.Query().Get("exp"))
	assert.True(t, httpserver.VerifySignedPath("stable-secret", parsed.Path,
		parsed.Query().Get("exp"), parsed.Query().Get("sig")))
}
