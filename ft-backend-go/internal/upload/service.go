// Package upload implements file upload with safe path construction.
//
// 修复 PROJECT_REVIEW.md 问题10: FileStorageUtil 路径拼接错误。
// 旧代码 return "/" + uploadDir + subDir + "/" + fileName;
// 当 uploadDir = "./uploads/" 时返回 "/./uploads/avt/xxx.jpg" — 开头 "/" 让路径
// 变成绝对路径，中间还有 "./"。
// 本实现用 path.Join 统一拼接，返回相对 web 路径如 "/uploads/avt/xxx.jpg"。
package upload

import (
	"context"
	"errors"
	"fmt"
	"io"
	"mime/multipart"
	"path"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"github.com/google/uuid"
)

// Category enumerates upload categories mapped to subdirectories.
type Category string

const (
	CategoryAvatar  Category = "avt"
	CategoryLostPet Category = "lostpet"
	CategoryPic     Category = "pic"
)

// Storage is the abstraction over the storage backend (local disk by default;
// S3/OSS adapter can be plugged in).
type Storage interface {
	// Save writes the file content to <uploadDir>/<subDir>/<filename> and
	// returns the relative web path (e.g. /uploads/avt/xxx.jpg).
	Save(ctx context.Context, subDir, filename string, r io.Reader) (relPath string, err error)
	// Delete removes the file at the given relative path.
	Delete(ctx context.Context, relPath string) error
}

// Config holds upload configuration. Values are parsed once by configapp.
type Config struct {
	UploadDir string
	BaseURL   string
	// URLSecret signs public /uploads/* URLs; URLTTL defaults to 1h.
	URLSecret string
	URLTTL    time.Duration
}

// Service is the upload business-logic interface.
type Service interface {
	Upload(ctx context.Context, userID int64, category Category, uuidStr string, fh *multipart.FileHeader) (string, error)
	Delete(ctx context.Context, userID int64, category Category, uuidStr string) error
}

// service implements Service.
type service struct {
	storage Storage
	cfg     Config
}

// NewService constructs an upload Service.
func NewService(storage Storage, cfg Config) Service {
	return &service{storage: storage, cfg: cfg}
}

// Upload stores the file and returns the relative web path.
// 修复问题10: 用 path.Join 拼接，返回 /uploads/<category>/<userid>/<filename>.
func (s *service) Upload(ctx context.Context, userID int64, category Category, uuidStr string, fh *multipart.FileHeader) (string, error) {
	if userID == 0 {
		return "", httpserver.ErrUnauthorized
	}
	// Determine filename: reuse provided uuid or generate a new one.
	name := uuidStr
	if name == "" {
		name = uuid.NewString()
	}
	// Preserve extension from the uploaded filename.
	ext := filepath.Ext(fh.Filename)
	if ext == "" {
		ext = ".jpg"
	}
	filename := name + ext

	// subDir = <category>/<userid>  (per-user namespacing)
	subDir := path.Join(string(category), fmt.Sprintf("%d", userID))

	src, err := fh.Open()
	if err != nil {
		return "", fmt.Errorf("open upload: %w", err)
	}
	defer src.Close()

	rootRel, err := s.storage.Save(ctx, subDir, filename, src)
	if err != nil {
		return "", mapStorageError(err)
	}
	// Compose the public web path: /uploads/<root-relative path>.
	// 修复问题10: 用 path.Join 拼接，绝不手拼字符串；返回干净的相对 web 路径
	// 如 "/uploads/avt/42/abc-uuid.jpg"，可被静态文件处理器直接服务。
	webPath := path.Clean(path.Join("/uploads", rootRel))
	// Guard against a leading "./" or ".." sneaking in from a misconfigured
	// storage implementation (defense in depth).
	if !strings.HasPrefix(webPath, "/uploads/") && webPath != "/uploads" {
		return "", fmt.Errorf("invalid web path: %s", webPath)
	}
	// UPLOAD_BASE_URL turns the relative path into an absolute one (e.g. when
	// files are served by a CDN); empty means "serve from this origin".
	// TTL<=0 issues a stable capability URL (no expiry); a positive TTL is
	// supported for short-lived links.
	exp := int64(0)
	if s.cfg.URLTTL > 0 {
		exp = time.Now().Add(s.cfg.URLTTL).Unix()
	}
	sig := httpserver.SignPath(s.cfg.URLSecret, webPath, exp)
	sep := "?"
	if strings.Contains(webPath, "?") {
		sep = "&"
	}
	return AbsoluteURL(s.cfg.BaseURL, webPath) + sep +
		"exp=" + strconv.FormatInt(exp, 10) + "&sig=" + sig, nil
}

func (s *service) Delete(ctx context.Context, userID int64, category Category, uuidStr string) error {
	if uuidStr == "" {
		return httpserver.ErrBadRequest
	}
	subDir := path.Join(string(category), fmt.Sprintf("%d", userID))
	// Storage expects a root-relative path (no leading /uploads/).
	rootRel := path.Join(subDir, uuidStr)
	return mapStorageError(s.storage.Delete(ctx, rootRel))
}

// mapStorageError turns client-caused path rejections into 400; everything
// else stays an internal error.
func mapStorageError(err error) error {
	if errors.Is(err, ErrInvalidPath) {
		return httpserver.ErrBadRequest
	}
	return err
}

// AbsoluteURL returns the full URL for a stored relative path, if a base URL
// is configured. Otherwise returns the relative path.
func AbsoluteURL(baseURL, relPath string) string {
	relPath = path.Clean(relPath)
	if baseURL == "" {
		return relPath
	}
	return strings.TrimRight(baseURL, "/") + relPath
}
