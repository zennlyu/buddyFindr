package api

import (
	"io"
	"net/http"
	"testing"
)

// TestProtectedEndpointsRequireAuth is a route-group regression guard: these
// endpoints must stay behind AuthMiddleware. A route accidentally mounted in a
// public group would answer 200/400 instead of 401.
func TestProtectedEndpointsRequireAuth(t *testing.T) {
	h := New(t)
	defer h.Close()

	cases := []struct {
		method string
		path   string
	}{
		{http.MethodGet, "/v1/pets/1"},
		{http.MethodPost, "/v1/pet"},
		{http.MethodGet, "/v1/user/1"},
		{http.MethodGet, "/v1/gps/1"},
		{http.MethodGet, "/v1/lost/1"},
		{http.MethodPost, "/v1/lost"},
		{http.MethodPost, "/v1/lost_collection"},
		{http.MethodGet, "/v1/following/1"},
		{http.MethodPost, "/v1/following"},
		{http.MethodGet, "/v1/conf/1"},
		{http.MethodGet, "/v1/pic/1"},
		{http.MethodPut, "/v1/collar/1/buzz"},
		{http.MethodPost, "/v1/upload/avt/00000000-0000-0000-0000-000000000000"},
		{http.MethodGet, "/v1/chat/ws"},
		{http.MethodGet, "/v1/notify/ws"},
	}

	for _, tc := range cases {
		t.Run(tc.method+" "+tc.path, func(t *testing.T) {
			resp, err := h.Do(tc.method, tc.path, nil)
			if err != nil {
				t.Fatal(err)
			}
			defer resp.Body.Close()
			if resp.StatusCode != http.StatusUnauthorized {
				body, _ := io.ReadAll(resp.Body)
				t.Fatalf("status = %d, want 401 (body %s)", resp.StatusCode, body)
			}
		})
	}
}
