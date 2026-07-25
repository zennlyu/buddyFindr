package device

import (
	"encoding/json"
	"net/http"

	"github.com/go-playground/validator/v10"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// decodeJSON reads + validates the JSON body.
func decodeJSON(r *http.Request, v *validator.Validate, dst interface{}) error {
	if err := json.NewDecoder(r.Body).Decode(dst); err != nil {
		return httpserver.ErrBadRequest
	}
	if err := v.Struct(dst); err != nil {
		return httpserver.NewAppError(http.StatusBadRequest, "VALIDATION_FAILED", err.Error(), err)
	}
	return nil
}

// GpsPoint is a single collar location reading (latest or track point).
type GpsPoint struct {
	CID       string  `json:"cid"`
	Longitude float64 `json:"longitude"`
	Latitude  float64 `json:"latitude"`
	Status    int     `json:"status"`
	Mode      int     `json:"mode"`
	TS        int64   `json:"ts"`
}

// PetGps is the response for GET /v1/gps/{pet_id} (pet + latest gps).
type PetGps struct {
	Pet PetSummary `json:"pet"`
	Gps *GpsInfo   `json:"gps"`
}

// PetSummary is the pet portion of a GPS/neighbour response.
type PetSummary struct {
	PetID  string `json:"pet_id"`
	Name   string `json:"name"`
	Avt    string `json:"avt"`
	Status string `json:"status"`
}

// GpsInfo is the collar/gps portion of a GPS/neighbour response.
type GpsInfo struct {
	CID       string  `json:"cid"`
	Longitude float64 `json:"longitude"`
	Latitude  float64 `json:"latitude"`
	Status    int     `json:"status,omitempty"`
	Mode      int     `json:"mode,omitempty"`
}

// TrackPoint is one element of a track response.
type TrackPoint struct {
	Longitude float64 `json:"longitude"`
	Latitude  float64 `json:"latitude"`
	TS        int64   `json:"ts"`
}

// Pic is a collar snapshot image record.
type Pic struct {
	PicID    string      `json:"pic_id"`
	UserID   int64       `json:"-"`
	CID      string      `json:"cid"`
	Path     string      `json:"path"`
	Location PicLocation `json:"location"`
}

// PicLocation is the geo/time metadata for a pic.
type PicLocation struct {
	Lo float64 `json:"lo"`
	La float64 `json:"la"`
	TS string  `json:"ts"`
}

// Neighbour is one element of the /v1/neighbours response.
type Neighbour struct {
	Pet  PetSummary    `json:"pet"`
	Gps  GpsInfo       `json:"gps"`
	User NeighbourUser `json:"user"`
}

// NeighbourUser is the user portion of a neighbour response.
type NeighbourUser struct {
	UserID   string `json:"userid"`
	RecvChat int    `json:"recv_chat"`
}

// NeighbourQuery holds the filters for GET /v1/neighbours.
type NeighbourQuery struct {
	Family int     // required
	Lo     float64 // required
	La     float64 // required
	Radius float64 // km
	Breed  string
	Gender int
	MinAge float64
	MaxAge float64
}

// PicQuery holds the pagination/filter for GET /v1/pics/{userid}.
type PicQuery struct {
	UserID   int64
	CID      string
	PageNum  int
	PageSize int
}
