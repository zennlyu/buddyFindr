package uploadresign

import (
	"net/url"
	"strconv"
	"testing"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

func TestSignRelativePath(t *testing.T) {
	now := time.Unix(1000, 0)
	got := Sign("/uploads/avt/1/a.jpg", "secret", 0, now)
	u, err := url.Parse(got)
	if err != nil {
		t.Fatal(err)
	}
	if u.Path != "/uploads/avt/1/a.jpg" {
		t.Fatalf("path = %q", u.Path)
	}
	if u.Query().Get("exp") != "0" {
		t.Fatalf("exp = %q", u.Query().Get("exp"))
	}
	if !httpserver.VerifySignedPath("secret", u.Path, "0", u.Query().Get("sig")) {
		t.Fatal("signature does not verify")
	}
}

func TestSignExpiring(t *testing.T) {
	now := time.Unix(1000, 0)
	got := Sign("/uploads/pic/2/b.jpg", "secret", time.Hour, now)
	u, _ := url.Parse(got)
	want := strconv.FormatInt(now.Add(time.Hour).Unix(), 10)
	if u.Query().Get("exp") != want {
		t.Fatalf("exp = %q, want %q", u.Query().Get("exp"), want)
	}
}

func TestSignLeavesOtherPayloadsAlone(t *testing.T) {
	for _, raw := range []string{"", "https://example.com/a.jpg", "/static/a.jpg", "/uploads/avt/1/a.jpg?exp=1&sig=abc"} {
		if got := Sign(raw, "secret", 0, time.Now()); got != raw {
			t.Fatalf("Sign(%q) = %q, want unchanged", raw, got)
		}
	}
}

func TestSignAbsoluteURL(t *testing.T) {
	got := Sign("https://res.example.com/uploads/avt/3/c.jpg", "secret", 0, time.Now())
	u, _ := url.Parse(got)
	if u.Host != "res.example.com" || u.Path != "/uploads/avt/3/c.jpg" {
		t.Fatalf("unexpected URL: %s", got)
	}
	if u.Query().Get("sig") == "" {
		t.Fatal("missing signature")
	}
}
