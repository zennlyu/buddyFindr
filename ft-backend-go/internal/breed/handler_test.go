package breed

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory breed.Repository.
type fakeRepo struct{ rows []Breed }

func (f *fakeRepo) List(_ context.Context) ([]Breed, error) { return f.rows, nil }

// TestList_GroupsByFamilyAndLang: GET /v1/breeds?lang=EN returns {cat:[...], dog:[...]}
// with the English name and family grouping per the OpenAPI BreedsResponse.
func TestList_GroupsByFamilyAndLang(t *testing.T) {
	repo := &fakeRepo{rows: []Breed{
		{ID: 1, Family: 0, BreedZh: "阿比西尼亚猫", BreedEn: "Abyssinian"},
		{ID: 2, Family: 0, BreedZh: "美短", BreedEn: "American Shorthair"},
		{ID: 47, Family: 1, BreedZh: "贵宾犬", BreedEn: "Poodle"},
	}}
	h := NewHandler(repo, nil)

	// EN → English names.
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/breeds?lang=EN", nil)
	h.list(w, req)
	require.Equal(t, http.StatusOK, w.Code)

	var resp struct {
		Data Breeds `json:"data"`
	}
	require.NoError(t, json.Unmarshal(w.Body.Bytes(), &resp))
	require.Len(t, resp.Data.Cat, 2)
	require.Len(t, resp.Data.Dog, 1)
	assert.Equal(t, int64(1), resp.Data.Cat[0].ID)
	assert.Equal(t, "Abyssinian", resp.Data.Cat[0].Breed)
	assert.Equal(t, int64(47), resp.Data.Dog[0].ID)
	assert.Equal(t, "Poodle", resp.Data.Dog[0].Breed)
}

// TestList_DefaultLangEN: omitting lang defaults to English.
func TestList_DefaultLangEN(t *testing.T) {
	repo := &fakeRepo{rows: []Breed{{ID: 1, Family: 0, BreedZh: "猫", BreedEn: "Cat"}}}
	h := NewHandler(repo, nil)
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/breeds", nil)
	h.list(w, req)
	require.Equal(t, http.StatusOK, w.Code)

	var resp struct {
		Data Breeds `json:"data"`
	}
	require.NoError(t, json.Unmarshal(w.Body.Bytes(), &resp))
	assert.Equal(t, "Cat", resp.Data.Cat[0].Breed)
}

// TestList_LangZH: lang=ZH returns Chinese names.
func TestList_LangZH(t *testing.T) {
	repo := &fakeRepo{rows: []Breed{{ID: 1, Family: 0, BreedZh: "阿比西尼亚猫", BreedEn: "Abyssinian"}}}
	h := NewHandler(repo, nil)
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/v1/breeds?lang=ZH", nil)
	h.list(w, req)
	require.Equal(t, http.StatusOK, w.Code)

	var resp struct {
		Data Breeds `json:"data"`
	}
	require.NoError(t, json.Unmarshal(w.Body.Bytes(), &resp))
	assert.Equal(t, "阿比西尼亚猫", resp.Data.Cat[0].Breed)
}
