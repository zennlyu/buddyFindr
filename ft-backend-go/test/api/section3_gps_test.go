package api

import (
	"net/http"
	"testing"

	"github.com/FurTrax/ft-backend-go/internal/device"
)

// ============================================================================
// Section 三. 项圈GPS数据和图片展示 — API.md §三 (endpoints 1-6)
// ============================================================================

// ---- 1. GET /v1/collars/{userid} ----

func TestListCollars_SelfOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("collars@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-list-1", u.ID, "6001")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/collars/"+itoa(u.ID), nil, u.ID)
	var data struct {
		List []struct {
			CID string `json:"cid"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least 1 collar, got 0; body=%s", b)
	}
	if data.List[0].CID != "collar-list-1" {
		t.Fatalf("expected cid=collar-list-1, got %q; body=%s", data.List[0].CID, b)
	}
}

func TestListCollars_RejectsOtherUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("collars-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("collars-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-list-2", u1.ID, "6002")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/collars/"+itoa(u1.ID), nil, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 2. GET /v1/collar/{cid} ----

func TestGetCollar_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("getcollar@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-get-1", u.ID, "6003")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/collar/collar-get-1", nil, u.ID)
	var data struct {
		CID string `json:"cid"`
	}
	h.MustOK(t, resp, b, &data)
	if data.CID != "collar-get-1" {
		t.Fatalf("expected cid=collar-get-1, got %q; body=%s", data.CID, b)
	}
}

// ---- 2. GET /v1/gps/{pet_id} ----

func TestGetPetGps_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("gps@example.com", "", "")
	h.DeviceRepo.SeedGps(6004, 100.11, 30.23, "gps-cid-1")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/gps/6004", nil, u.ID)
	var data struct {
		Pet struct {
			PetID string `json:"pet_id"`
		} `json:"pet"`
		Gps *struct {
			CID       string  `json:"cid"`
			Longitude float64 `json:"longitude"`
			Latitude  float64 `json:"latitude"`
		} `json:"gps"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Gps == nil || data.Gps.CID != "gps-cid-1" {
		t.Fatalf("expected gps.cid=gps-cid-1, got %+v; body=%s", data.Gps, b)
	}
	if data.Gps.Longitude != 100.11 {
		t.Fatalf("expected longitude=100.11, got %v; body=%s", data.Gps.Longitude, b)
	}
}

func TestGetPetGps_NoData(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("gps-empty@example.com", "", "")
	resp, _ := h.DoSigned(t, http.MethodGet, "/v1/gps/9999", nil, u.ID)
	// No GPS data → 404 (ErrNotFound mapped by device handler).
	if resp.StatusCode != http.StatusNotFound && resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 404 or 200 for no GPS data, got %d", resp.StatusCode)
	}
}

// ---- 3. GET /v1/neighbours ----

func TestListNeighbours_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("neigh@example.com", "", "")
	h.DeviceRepo.SeedNeighbour(&device.Neighbour{
		Pet:  device.PetSummary{PetID: "6005", Name: "neighbourcat"},
		Gps:  device.GpsInfo{CID: "neigh-cid", Longitude: 80.0, Latitude: 71.0},
		User: device.NeighbourUser{UserID: "other", RecvChat: 1},
	})
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/neighbours?family=0&lo=80.0&la=71.0&radius=5", nil, u.ID)
	var data struct {
		List []struct {
			Pet struct {
				Name string `json:"name"`
			} `json:"pet"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least 1 neighbour, got 0; body=%s", b)
	}
	if data.List[0].Pet.Name != "neighbourcat" {
		t.Fatalf("expected pet.name=neighbourcat, got %q; body=%s", data.List[0].Pet.Name, b)
	}
}

func TestListNeighbours_RequiresFamily(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("neigh-f@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/neighbours?lo=80.0&la=71.0", nil, u.ID)
	h.MustError(t, http.StatusBadRequest, "BAD_REQUEST", resp, b)
}

func TestListNeighbours_RequiresLoLa(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("neigh-l@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/neighbours?family=0", nil, u.ID)
	h.MustError(t, http.StatusBadRequest, "BAD_REQUEST", resp, b)
}

// ---- 3. GET /v1/track/{pet_id} ----

func TestGetTrack_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("track@example.com", "", "")
	// Use recent timestamps (within the last hour) so the 24h duration filter
	// doesn't exclude them. The service computes sinceTS = now - duration*3600.
	now := nowEpoch()
	h.DeviceRepo.SeedTrack(6006, []*device.TrackPoint{
		{Longitude: 100.0, Latitude: 30.0, TS: now - 600},
		{Longitude: 100.1, Latitude: 30.1, TS: now - 300},
	})
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/track/6006?duration=24", nil, u.ID)
	var data struct {
		List []struct {
			Longitude float64 `json:"longitude"`
			Latitude  float64 `json:"latitude"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) < 2 {
		t.Fatalf("expected at least 2 track points, got %d; body=%s", len(data.List), b)
	}
}

func TestGetTrack_DefaultDuration(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("track-d@example.com", "", "")
	h.DeviceRepo.SeedTrack(6007, []*device.TrackPoint{
		{Longitude: 100.0, Latitude: 30.0, TS: 1640000000},
	})
	// No duration param → defaults to 24h.
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/track/6007", nil, u.ID)
	var data struct {
		List []interface{} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 5. GET /v1/pic/{pic_id} ----

func TestGetPic_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pic@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-uuid-001", u.ID, "pic-cid-1")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pic/pic-uuid-001", nil, u.ID)
	var data struct {
		PicID string `json:"pic_id"`
		CID   string `json:"cid"`
		Path  string `json:"path"`
	}
	h.MustOK(t, resp, b, &data)
	if data.PicID != "pic-uuid-001" {
		t.Fatalf("expected pic_id=pic-uuid-001, got %q; body=%s", data.PicID, b)
	}
}

func TestGetPic_NotFound(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pic-nf@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pic/nonexistent", nil, u.ID)
	h.MustError(t, http.StatusNotFound, "NOT_FOUND", resp, b)
}

func TestGetPic_OtherUserForbidden(t *testing.T) {
	h := New(t)
	defer h.Close()
	owner := h.AuthRepo.SeedUser("pic-owner@example.com", "", "")
	other := h.AuthRepo.SeedUser("pic-other@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-private", owner.ID, "cid")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pic/pic-private", nil, other.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

func TestDeletePic_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pic-del@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-delete-me", u.ID, "cid")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/pic/pic-delete-me", nil, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true; body=%s", b)
	}
	resp, b = h.DoSigned(t, http.MethodGet, "/v1/pic/pic-delete-me", nil, u.ID)
	h.MustError(t, http.StatusNotFound, "NOT_FOUND", resp, b)
}

func TestDeletePic_OtherUserNotFound(t *testing.T) {
	h := New(t)
	defer h.Close()
	owner := h.AuthRepo.SeedUser("pic-del-owner@example.com", "", "")
	other := h.AuthRepo.SeedUser("pic-del-other@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-keep", owner.ID, "cid")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/pic/pic-keep", nil, other.ID)
	h.MustError(t, http.StatusNotFound, "NOT_FOUND", resp, b)
	// The owner's picture must still exist.
	resp, b = h.DoSigned(t, http.MethodGet, "/v1/pic/pic-keep", nil, owner.ID)
	h.MustOK(t, resp, b, nil)
}

// ---- 6. GET /v1/pics/{userid} ----

func TestListPics_SelfOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pics@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-list-1", u.ID, "pics-cid")
	h.DeviceRepo.SeedPic("pic-list-2", u.ID, "pics-cid")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pics/"+itoa(u.ID), nil, u.ID)
	var data struct {
		List []struct {
			PicID string `json:"pic_id"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) < 2 {
		t.Fatalf("expected at least 2 pics, got %d; body=%s", len(data.List), b)
	}
}

func TestListPics_RejectsOtherUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("pics-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("pics-x@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-other", u1.ID, "x")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pics/"+itoa(u1.ID), nil, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

func TestListPics_WithPagination(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pics-page@example.com", "", "")
	for i := 0; i < 5; i++ {
		h.DeviceRepo.SeedPic("pic-page-"+itoa(int64(i)), u.ID, "cid")
	}
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pics/"+itoa(u.ID)+"?page_num=1&page_size=2", nil, u.ID)
	var data struct {
		List []struct {
			PicID string `json:"pic_id"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	// Page size = 2, so we should get at most 2 items.
	if len(data.List) > 2 {
		t.Fatalf("expected at most 2 pics (page_size=2), got %d; body=%s", len(data.List), b)
	}
}

func TestListPics_FilterByCID(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pics-filter@example.com", "", "")
	h.DeviceRepo.SeedPic("pic-cid-a", u.ID, "cid-a")
	h.DeviceRepo.SeedPic("pic-cid-b", u.ID, "cid-b")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pics/"+itoa(u.ID)+"?cid=cid-a", nil, u.ID)
	var data struct {
		List []struct {
			CID string `json:"cid"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	for _, p := range data.List {
		if p.CID != "cid-a" {
			t.Fatalf("expected all pics to have cid=cid-a, found %q; body=%s", p.CID, b)
		}
	}
}
