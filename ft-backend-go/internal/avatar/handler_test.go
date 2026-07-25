package avatar

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type fakeRepo struct{ rows []Avatar }

func (f *fakeRepo) List(_ context.Context) ([]Avatar, error) { return f.rows, nil }

// TestList_GroupsByCategory: GET /v1/avatars returns {list:[{categ, avts:[...]}]}
// grouped by category, per the OpenAPI AvatarsResponse.
func TestList_GroupsByCategory(t *testing.T) {
	repo := &fakeRepo{rows: []Avatar{
		{ID: 1, Category: "cat", Path: "/avt/cat1.png"},
		{ID: 2, Category: "cat", Path: "/avt/cat2.png"},
		{ID: 3, Category: "dog", Path: "/avt/dog1.png"},
	}}
	h := NewHandler(repo, nil)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/avatars", nil)
	h.list(w, req)
	require.Equal(t, http.StatusOK, w.Code)

	var resp struct {
		Data struct {
			List []*AvatarGroup `json:"list"`
		} `json:"data"`
	}
	require.NoError(t, json.Unmarshal(w.Body.Bytes(), &resp))
	require.Len(t, resp.Data.List, 2)
	assert.Equal(t, "cat", resp.Data.List[0].Category)
	assert.Equal(t, []string{"/avt/cat1.png", "/avt/cat2.png"}, resp.Data.List[0].Paths)
	assert.Equal(t, "dog", resp.Data.List[1].Category)
	assert.Equal(t, []string{"/avt/dog1.png"}, resp.Data.List[1].Paths)
}
