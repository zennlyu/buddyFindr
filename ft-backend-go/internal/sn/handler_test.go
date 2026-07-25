package sn

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestResolve_Redirects: GET /v1/sn/{tag_id} returns 302 with a Location
// header pointing to the tag-info page carrying the tag_id. 修复 L1 契约.
func TestResolve_Redirects(t *testing.T) {
	h := NewHandler("https://followcat.me", nil)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/sn/1562280474850627584", nil)
	req.SetPathValue("tag_id", "1562280474850627584")
	h.resolve(w, req)

	require.Equal(t, http.StatusFound, w.Code)
	loc := w.Header().Get("Location")
	assert.Equal(t, "https://followcat.me/tag/info.html?tag_id=1562280474850627584", loc)
}

// TestResolve_DefaultBaseURL: an empty baseURL falls back to the default origin.
func TestResolve_DefaultBaseURL(t *testing.T) {
	h := NewHandler("", nil)
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/sn/abc", nil)
	req.SetPathValue("tag_id", "abc")
	h.resolve(w, req)
	require.Equal(t, http.StatusFound, w.Code)
	assert.Contains(t, w.Header().Get("Location"), "/tag/info.html?tag_id=abc")
}
