package httpserver

import (
	"net/http/httptest"
	"testing"
)

func TestQueryPage(t *testing.T) {
	tests := []struct {
		name  string
		query string
		want  Page
	}{
		{"defaults", "", Page{1, 10}},
		{"canonical", "?page=2&size=25", Page{2, 25}},
		{"legacy names", "?page_num=3&page_size=20", Page{3, 20}},
		{"canonical wins", "?page=2&page_num=9&size=15&page_size=99", Page{2, 15}},
		{"invalid falls back", "?page=0&size=abc", Page{1, 10}},
		{"size capped", "?size=1000", Page{1, MaxPageSize}},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			req := httptest.NewRequest("GET", "/v1/list"+tc.query, nil)
			if got := QueryPage(req); got != tc.want {
				t.Fatalf("QueryPage = %+v, want %+v", got, tc.want)
			}
		})
	}
	page := Page{Number: 3, Size: 10}
	if got := page.Offset(); got != 20 {
		t.Fatalf("Offset = %d, want 20", got)
	}
}
