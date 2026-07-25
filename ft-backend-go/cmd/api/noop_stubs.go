package main

// noop_stub_repos.go contains stub repository implementations so the skeleton
// compiles and runs before sqlc-generated query code is wired in.
// Each returns a zero value or a "not implemented" style error; replace with
// real sqlc-backed adapters in production.

import (
	"context"
	"errors"

	"github.com/FurTrax/ft-backend-go/internal/auth"
	"github.com/FurTrax/ft-backend-go/internal/chat"
	"github.com/FurTrax/ft-backend-go/internal/config"
	"github.com/FurTrax/ft-backend-go/internal/device"
	"github.com/FurTrax/ft-backend-go/internal/lostpet"
	"github.com/FurTrax/ft-backend-go/internal/notify"
	"github.com/FurTrax/ft-backend-go/internal/pet"
	"github.com/FurTrax/ft-backend-go/internal/social"
	"github.com/FurTrax/ft-backend-go/internal/user"
)

var errNotImplemented = errors.New("repository not implemented; run sqlc generate and wire the adapter")

// ---- auth ----

type noopAuthRepo struct{}

func (noopAuthRepo) GetUserByPhone(_ context.Context, _ string) (*auth.User, error) {
	return nil, auth.ErrUserNotFound
}
func (noopAuthRepo) GetUserByEmail(_ context.Context, _ string) (*auth.User, error) {
	return nil, auth.ErrUserNotFound
}
func (noopAuthRepo) GetUserByThirdParty(_ context.Context, _ int, _ string) (*auth.User, error) {
	return nil, auth.ErrUserNotFound
}
func (noopAuthRepo) GetUserByUserID(_ context.Context, id int64) (*auth.User, error) {
	return nil, auth.ErrUserNotFound
}
func (noopAuthRepo) EmailExists(_ context.Context, _ string) (bool, error) {
	return false, nil
}
func (noopAuthRepo) CreateUser(_ context.Context, _ auth.CreateUserParams) (*auth.User, error) {
	return &auth.User{ID: 1}, nil
}
func (noopAuthRepo) UpdateUserPassword(_ context.Context, _ int64, _ string) error {
	return errNotImplemented
}

// ---- user ----

type noopUserRepo struct{}

func (noopUserRepo) GetByID(_ context.Context, id int64) (*user.UserProfile, error) {
	return &user.UserProfile{ID: id}, nil
}
func (noopUserRepo) UpdateProfile(_ context.Context, id int64, _ user.UpdateProfileParams) (*user.UserProfile, error) {
	return &user.UserProfile{ID: id}, nil
}
func (noopUserRepo) UpdatePassword(_ context.Context, _ int64, _ string) error { return nil }
func (noopUserRepo) GetPasswordHash(_ context.Context, _ int64) (*string, error) {
	return nil, nil
}
func (noopUserRepo) UpsertFCMToken(_ context.Context, _ int64, _ user.FCMTokenParams) error {
	return nil
}
func (noopUserRepo) Delete(_ context.Context, _ int64) error { return nil }
func (noopUserRepo) UpdateWifi(_ context.Context, _ int64, _ user.UpdateWifiParams) error {
	return nil
}
func (noopUserRepo) UpdateHotspot(_ context.Context, _ int64, _ user.UpdateHotspotParams) error {
	return nil
}

// ---- pet ----

type noopPetRepo struct{}

func (noopPetRepo) Create(_ context.Context, userID int64, _ pet.CreatePetParams) (*pet.Pet, error) {
	return &pet.Pet{UserID: userID}, nil
}
func (noopPetRepo) GetByID(_ context.Context, id int64) (*pet.Pet, error) {
	return &pet.Pet{ID: id}, nil
}
func (noopPetRepo) ListByUser(_ context.Context, _ int64) ([]*pet.Pet, error) { return nil, nil }
func (noopPetRepo) Update(_ context.Context, id int64, _ pet.CreatePetParams) (*pet.Pet, error) {
	return &pet.Pet{ID: id}, nil
}
func (noopPetRepo) UpdateStatus(_ context.Context, _ int64, _ string) error { return nil }
func (noopPetRepo) Delete(_ context.Context, _ int64) error                 { return nil }
func (noopPetRepo) VerifyOwnership(_ context.Context, _ int64, _ int64) error {
	return nil
}

// ---- lostpet ----

type noopLostPetRepo struct{}

func (noopLostPetRepo) Create(_ context.Context, userID int64, _ lostpet.PublishParams) (*lostpet.LostPet, error) {
	return &lostpet.LostPet{UserID: userID, Status: lostpet.StatusLost}, nil
}
func (noopLostPetRepo) GetByPetID(_ context.Context, petID int64) (*lostpet.LostPet, error) {
	return &lostpet.LostPet{PetID: petID, Status: lostpet.StatusLost}, nil
}
func (noopLostPetRepo) Delete(_ context.Context, _ int64, _ int64) error { return nil }
func (noopLostPetRepo) ListByUser(_ context.Context, _ int64) ([]*lostpet.LostPet, error) {
	return nil, nil
}
func (noopLostPetRepo) ListNearby(_ context.Context, _ lostpet.NearbyParams) ([]*lostpet.LostPet, error) {
	return nil, nil
}
func (noopLostPetRepo) Collect(_ context.Context, _ int64, _ int64) error { return nil }
func (noopLostPetRepo) Uncollect(_ context.Context, _ int64, _ int64) error {
	return nil
}
func (noopLostPetRepo) ListCollections(_ context.Context, _ int64, _, _ float64, _, _ int) ([]*lostpet.LostPet, error) {
	return nil, nil
}

// ---- device ----

type noopDeviceRepo struct{}

func (noopDeviceRepo) Bind(_ context.Context, p device.BindParams) (*device.Collar, error) {
	return &device.Collar{CID: p.CID}, nil
}
func (noopDeviceRepo) GetByCID(_ context.Context, cid string) (*device.Collar, error) {
	return &device.Collar{CID: cid}, nil
}
func (noopDeviceRepo) ListByUser(_ context.Context, _ int64) ([]*device.Collar, error) {
	return nil, nil
}
func (noopDeviceRepo) SetMode(_ context.Context, _ string, _ int) error    { return nil }
func (noopDeviceRepo) SetVisible(_ context.Context, _ string, _ int) error { return nil }
func (noopDeviceRepo) UpdateBattery(_ context.Context, _ string, _ int) error {
	return nil
}
func (noopDeviceRepo) Unbind(_ context.Context, _ string) error { return nil }
func (noopDeviceRepo) GetLatestGps(_ context.Context, _ int64) (*device.GpsPoint, error) {
	return nil, device.ErrNotFound
}
func (noopDeviceRepo) ListTrack(_ context.Context, _ int64, _ int64) ([]*device.TrackPoint, error) {
	return nil, nil
}
func (noopDeviceRepo) InsertPic(_ context.Context, picID string, userID int64, _ string, _ string, _, _ float64, _ int64) (*device.Pic, error) {
	return &device.Pic{PicID: picID, UserID: userID}, nil
}
func (noopDeviceRepo) GetPic(_ context.Context, picID string) (*device.Pic, error) {
	return &device.Pic{PicID: picID}, nil
}
func (noopDeviceRepo) ListPics(_ context.Context, _ device.PicQuery) ([]*device.Pic, error) {
	return nil, nil
}
func (noopDeviceRepo) ListNeighbours(_ context.Context, _ device.NeighbourQuery) ([]*device.Neighbour, error) {
	return nil, nil
}

// ---- social ----

type noopSocialRepo struct{}

func (noopSocialRepo) Follow(_ context.Context, _, _ int64) error   { return nil }
func (noopSocialRepo) Unfollow(_ context.Context, _, _ int64) error { return nil }
func (noopSocialRepo) ListFollowing(_ context.Context, _ int64) ([]*social.Follow, error) {
	return nil, nil
}
func (noopSocialRepo) ListFollowers(_ context.Context, _ int64) ([]*social.Follow, error) {
	return nil, nil
}
func (noopSocialRepo) Block(_ context.Context, _, _ int64) error   { return nil }
func (noopSocialRepo) Unblock(_ context.Context, _, _ int64) error { return nil }
func (noopSocialRepo) ListBlocked(_ context.Context, _ int64) ([]*social.Block, error) {
	return nil, nil
}

// ---- chat ----

type noopChatRepo struct{}

func (noopChatRepo) SendMessage(_ context.Context, _ chat.Message) (string, error) {
	return "stub-mid", nil
}
func (noopChatRepo) GetChatList(_ context.Context, _ int64, _ string, _ int64, _, _ int) ([]*chat.Dialog, int, error) {
	return nil, 0, nil
}
func (noopChatRepo) GetDialog(_ context.Context, _, _ chat.Participant, _ int64, _ int, _ string) ([]*chat.Message, error) {
	return nil, nil
}
func (noopChatRepo) ListUndelivered(_ context.Context, _ int64) ([]*chat.Message, error) {
	return nil, nil
}
func (noopChatRepo) MarkDelivered(_ context.Context, _ string) error { return nil }

// ---- notify ----

type noopNotifyRepo struct{}

func (noopNotifyRepo) SavePushMessage(_ context.Context, _ string, _ int64, _ notify.PushMessage, _ int64) error {
	return nil
}
func (noopNotifyRepo) ListPushMessages(_ context.Context, _ string, _, _ int) ([]*notify.PushMessage, error) {
	return nil, nil
}

// ---- config ----

type noopConfigRepo struct{}

func (noopConfigRepo) GetUserConfig(_ context.Context, _ int64) (*config.UserConfig, error) {
	return &config.UserConfig{Lang: "en_US", Measure: 1, RecvOffical: 1, RecvChat: 1}, nil
}
func (noopConfigRepo) UpdateUserConfig(_ context.Context, _ int64, _ config.UserConfig) error {
	return nil
}
func (noopConfigRepo) ListAvatars(_ context.Context) ([]*config.Avatar, error) { return nil, nil }
func (noopConfigRepo) ListBreeds(_ context.Context, _ string) (map[int][]*config.Breed, error) {
	return nil, nil
}
func (noopConfigRepo) ListZones(_ context.Context) ([]*config.Zone, error) { return nil, nil }
