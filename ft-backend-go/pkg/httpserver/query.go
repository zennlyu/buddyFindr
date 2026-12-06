package httpserver

import (
	"net/http"
	"strconv"
)

// Page is the canonical list pagination for every endpoint.
type Page struct {
	Number int // 1-based
	Size   int
}

// Offset is the SQL OFFSET for this page.
func (p Page) Offset() int { return (p.Number - 1) * p.Size }

// DefaultPageSize and MaxPageSize bound list queries.
const (
	DefaultPageSize = 10
	MaxPageSize     = 100
)

// QueryPage parses ?page=&size=, falling back to the legacy
// agency-era names ?page_num=&page_size= (still sent by older clients).
// Invalid or non-positive values fall back to the defaults; sizes are capped.
func QueryPage(r *http.Request) Page {
	q := r.URL.Query()
	number := firstPositive(q.Get("page"), q.Get("page_num"))
	size := firstPositive(q.Get("size"), q.Get("page_size"))
	if number <= 0 {
		number = 1
	}
	if size <= 0 {
		size = DefaultPageSize
	}
	if size > MaxPageSize {
		size = MaxPageSize
	}
	return Page{Number: number, Size: size}
}

func firstPositive(values ...string) int {
	for _, v := range values {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			return n
		}
	}
	return 0
}
