package api

import (
	"context"
	"fmt"
	"io"
	"strconv"
	"sync"
	"time"

	"github.com/FurTrax/ft-backend-go/internal/auth"
	"github.com/FurTrax/ft-backend-go/internal/avatar"
	"github.com/FurTrax/ft-backend-go/internal/breed"
	"github.com/FurTrax/ft-backend-go/internal/chat"
	"github.com/FurTrax/ft-backend-go/internal/device"
	"github.com/FurTrax/ft-backend-go/internal/lostpet"
	"github.com/FurTrax/ft-backend-go/internal/notify"
	"github.com/FurTrax/ft-backend-go/internal/pet"
	"github.com/FurTrax/ft-backend-go/internal/social"
	"github.com/FurTrax/ft-backend-go/internal/user"
	"github.com/FurTrax/ft-backend-go/internal/userconfig"
	"github.com/FurTrax/ft-backend-go/internal/zone"
)

// ============================================================================
// MemAuthRepo — implements auth.Repository
// ============================================================================

type MemAuthRepo struct {
	mu       sync.Mutex
	nextID   int64
	byEmail  map[string]*auth.User
	byPhone  map[string]*auth.User
	byUserID map[int64]*auth.User
	byThird  map[string]*auth.User // key = channel:thirdPartyID
}

func newMemAuthRepo() *MemAuthRepo {
	return &MemAuthRepo{
		nextID:   1000,
		byEmail:  make(map[string]*auth.User),
		byPhone:  make(map[string]*auth.User),
		byUserID: make(map[int64]*auth.User),
		byThird:  make(map[string]*auth.User),
	}
}

func (r *MemAuthRepo) GetUserByPhone(_ context.Context, fullPhone string) (*auth.User, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if u, ok := r.byPhone[fullPhone]; ok {
		return cloneUser(u), nil
	}
	return nil, auth.ErrUserNotFound
}

func (r *MemAuthRepo) GetUserByEmail(_ context.Context, email string) (*auth.User, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if u, ok := r.byEmail[email]; ok {
		return cloneUser(u), nil
	}
	return nil, auth.ErrUserNotFound
}

func (r *MemAuthRepo) GetUserByThirdParty(_ context.Context, channel int, thirdPartyID string) (*auth.User, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	key := fmt.Sprintf("%d:%s", channel, thirdPartyID)
	if u, ok := r.byThird[key]; ok {
		return cloneUser(u), nil
	}
	return nil, auth.ErrUserNotFound
}

func (r *MemAuthRepo) GetUserByUserID(_ context.Context, userID int64) (*auth.User, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if u, ok := r.byUserID[userID]; ok {
		return cloneUser(u), nil
	}
	return nil, auth.ErrUserNotFound
}

func (r *MemAuthRepo) EmailExists(_ context.Context, email string) (bool, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	_, ok := r.byEmail[email]
	return ok, nil
}

func (r *MemAuthRepo) CreateUser(_ context.Context, params auth.CreateUserParams) (*auth.User, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.nextID++
	u := &auth.User{ID: r.nextID, HasPwd: false}
	if params.Email != nil {
		u.Email = params.Email
		r.byEmail[*params.Email] = u
	}
	if params.Phone != nil {
		u.Phone = params.Phone
		r.byPhone[*params.Phone] = u
	}
	if params.Password != nil {
		u.Password = params.Password
		u.HasPwd = true
	}
	if params.Zone != nil {
		u.Zone = params.Zone
	}
	if params.Name != nil {
		u.Name = params.Name
	}
	if params.ThirdPartyID != nil && params.ThirdPartyChannel != nil {
		u.ThirdPartyID = params.ThirdPartyID
		u.ThirdPartyChannel = params.ThirdPartyChannel
		r.byThird[fmt.Sprintf("%d:%s", *params.ThirdPartyChannel, *params.ThirdPartyID)] = u
	}
	r.byUserID[u.ID] = u
	return cloneUser(u), nil
}

func (r *MemAuthRepo) UpdateUserPassword(_ context.Context, userID int64, hashed string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	u, ok := r.byUserID[userID]
	if !ok {
		return auth.ErrUserNotFound
	}
	u.Password = &hashed
	u.HasPwd = true
	if u.Email != nil {
		r.byEmail[*u.Email] = u
	}
	return nil
}

func cloneUser(u *auth.User) *auth.User {
	out := *u
	return &out
}

// SeedUser creates a user with an email + optional password and returns it.
// Tests use this to set up a known user before logging in.
func (r *MemAuthRepo) SeedUser(email, phone, hashedPassword string) *auth.User {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.nextID++
	u := &auth.User{ID: r.nextID, HasPwd: hashedPassword != ""}
	if email != "" {
		e := email
		u.Email = &e
		r.byEmail[email] = u
	}
	if phone != "" {
		p := phone
		u.Phone = &p
		r.byPhone[phone] = u
	}
	if hashedPassword != "" {
		p := hashedPassword
		u.Password = &p
	}
	r.byUserID[u.ID] = u
	return cloneUser(u)
}

// ============================================================================
// MemUserRepo — implements user.Repository
// ============================================================================

type MemUserRepo struct {
	mu     sync.Mutex
	byID   map[int64]*user.UserProfile
	hashes map[int64]string               // userID → stored password hash
	fcm    map[string]user.FCMTokenParams // key = userID:pid
	wifi   map[int64][]user.Hotspot
	hotsp  map[int64][]user.Hotspot
}

func newMemUserRepo() *MemUserRepo {
	return &MemUserRepo{
		byID:   make(map[int64]*user.UserProfile),
		hashes: make(map[int64]string),
		fcm:    make(map[string]user.FCMTokenParams),
		wifi:   make(map[int64][]user.Hotspot),
		hotsp:  make(map[int64][]user.Hotspot),
	}
}

func (r *MemUserRepo) GetByID(_ context.Context, id int64) (*user.UserProfile, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if p, ok := r.byID[id]; ok {
		out := *p
		return &out, nil
	}
	return nil, user.ErrNotFound
}

func (r *MemUserRepo) UpdateProfile(_ context.Context, id int64, params user.UpdateProfileParams) (*user.UserProfile, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	p, ok := r.byID[id]
	if !ok {
		return nil, user.ErrNotFound
	}
	if params.Name != nil {
		p.Name = *params.Name
	}
	if params.Avt != nil {
		p.Avt = *params.Avt
	}
	if params.Phone != nil {
		p.Phone = *params.Phone
	}
	if params.Email != nil {
		p.Email = *params.Email
	}
	if params.Birthday != nil {
		p.Birthday = *params.Birthday
	}
	if params.Zone != nil {
		p.Zone = *params.Zone
	}
	out := *p
	return &out, nil
}

func (r *MemUserRepo) UpdatePassword(_ context.Context, id int64, hashed string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	if _, ok := r.byID[id]; !ok {
		return user.ErrNotFound
	}
	r.hashes[id] = hashed
	r.byID[id].HasPwd = true
	return nil
}

func (r *MemUserRepo) GetPasswordHash(_ context.Context, id int64) (*string, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if _, ok := r.byID[id]; !ok {
		return nil, user.ErrNotFound
	}
	h, ok := r.hashes[id]
	if !ok {
		return nil, nil
	}
	return &h, nil
}

func (r *MemUserRepo) UpsertFCMToken(_ context.Context, userID int64, params user.FCMTokenParams) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.fcm[fmt.Sprintf("%d:%s", userID, params.PID)] = params
	return nil
}

func (r *MemUserRepo) Delete(_ context.Context, id int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	if _, ok := r.byID[id]; !ok {
		return user.ErrNotFound
	}
	delete(r.byID, id)
	delete(r.hashes, id)
	return nil
}

func (r *MemUserRepo) UpdateWifi(_ context.Context, userID int64, params user.UpdateWifiParams) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.wifi[userID] = params.Wifis
	return nil
}

func (r *MemUserRepo) UpdateHotspot(_ context.Context, userID int64, params user.UpdateHotspotParams) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.hotsp[userID] = params.Hotspots
	return nil
}

// SeedProfile creates a UserProfile row for testing.
func (r *MemUserRepo) SeedProfile(id int64, name, email string) *user.UserProfile {
	r.mu.Lock()
	defer r.mu.Unlock()
	p := &user.UserProfile{ID: id, Name: name, Email: email, HasPwd: false}
	r.byID[id] = p
	out := *p
	return &out
}

// SeedPassword sets a stored password hash for a user (for login tests).
func (r *MemUserRepo) SeedPassword(id int64, hashed string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.hashes[id] = hashed
	if p, ok := r.byID[id]; ok {
		p.HasPwd = true
	}
}

// ============================================================================
// MemPetRepo — implements pet.Repository
// ============================================================================

type MemPetRepo struct {
	mu     sync.Mutex
	nextID int64
	byID   map[int64]*pet.Pet
}

func newMemPetRepo() *MemPetRepo {
	return &MemPetRepo{nextID: 2000, byID: make(map[int64]*pet.Pet)}
}

func (r *MemPetRepo) Create(_ context.Context, userID int64, params pet.CreatePetParams) (*pet.Pet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.nextID++
	p := &pet.Pet{
		ID: r.nextID, UserID: userID, Name: params.Name, Avt: params.Avt,
		Birthday: params.Birthday, Gender: params.Gender, Breed: params.Breed,
		Weight: params.Weight, Cert: params.Cert, Family: params.Family,
		Photos: params.Photos, Status: "",
	}
	r.byID[p.ID] = p
	return clonePet(p), nil
}

func (r *MemPetRepo) GetByID(_ context.Context, id int64) (*pet.Pet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if p, ok := r.byID[id]; ok {
		return clonePet(p), nil
	}
	return nil, pet.ErrNotFound
}

func (r *MemPetRepo) ListByUser(_ context.Context, userID int64) ([]*pet.Pet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*pet.Pet
	for _, p := range r.byID {
		if p.UserID == userID {
			out = append(out, clonePet(p))
		}
	}
	return out, nil
}

func (r *MemPetRepo) Update(_ context.Context, id int64, params pet.CreatePetParams) (*pet.Pet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	p, ok := r.byID[id]
	if !ok {
		return nil, pet.ErrNotFound
	}
	p.Name = params.Name
	p.Avt = params.Avt
	p.Birthday = params.Birthday
	p.Gender = params.Gender
	p.Breed = params.Breed
	p.Weight = params.Weight
	p.Cert = params.Cert
	p.Family = params.Family
	p.Photos = params.Photos
	return clonePet(p), nil
}

func (r *MemPetRepo) UpdateStatus(_ context.Context, id int64, status string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	p, ok := r.byID[id]
	if !ok {
		return pet.ErrNotFound
	}
	p.Status = status
	return nil
}

func (r *MemPetRepo) Delete(_ context.Context, id int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	if _, ok := r.byID[id]; !ok {
		return pet.ErrNotFound
	}
	delete(r.byID, id)
	return nil
}

func clonePet(p *pet.Pet) *pet.Pet {
	out := *p
	if p.Photos != nil {
		out.Photos = append([]string(nil), p.Photos...)
	}
	return &out
}

// SeedPet inserts a pet with a known ID + owner (for ownership tests).
func (r *MemPetRepo) SeedPet(id, userID int64, name string) *pet.Pet {
	r.mu.Lock()
	defer r.mu.Unlock()
	if id > r.nextID {
		r.nextID = id
	}
	p := &pet.Pet{ID: id, UserID: userID, Name: name}
	r.byID[id] = p
	return clonePet(p)
}

// ============================================================================
// MemLostPetRepo — implements lostpet.Repository
// ============================================================================

type MemLostPetRepo struct {
	mu          sync.Mutex
	byPetID     map[int64]*lostpet.LostPet
	collections map[string]bool // key = userID:petID
}

func newMemLostPetRepo() *MemLostPetRepo {
	return &MemLostPetRepo{
		byPetID:     make(map[int64]*lostpet.LostPet),
		collections: make(map[string]bool),
	}
}

func (r *MemLostPetRepo) Create(_ context.Context, userID int64, params lostpet.PublishParams) (*lostpet.LostPet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	lp := &lostpet.LostPet{
		PetID: params.PetID, UserID: userID, Owner: params.Owner, Zone: params.Zone,
		Phone: params.Phone, Email: params.Email, Avt: params.Avt, Name: params.Name,
		Photos: params.Photos, Title: params.Title, Info: params.Info,
		Reward: params.Reward, LostTS: params.LostTS, Lo: params.Lo, La: params.La,
		Status: lostpet.StatusLost, ShareTrack: 1,
	}
	r.byPetID[params.PetID] = lp
	return cloneLostPet(lp), nil
}

func (r *MemLostPetRepo) GetByPetID(_ context.Context, petID int64) (*lostpet.LostPet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if lp, ok := r.byPetID[petID]; ok && lp.Status == lostpet.StatusLost {
		return cloneLostPet(lp), nil
	}
	return nil, lostpet.ErrNotFound
}

func (r *MemLostPetRepo) Delete(_ context.Context, userID, petID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	lp, ok := r.byPetID[petID]
	if !ok || lp.UserID != userID {
		return lostpet.ErrNotFound
	}
	delete(r.byPetID, petID)
	return nil
}

func (r *MemLostPetRepo) SetStatus(_ context.Context, userID, petID int64, status string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	lp, ok := r.byPetID[petID]
	if !ok || lp.UserID != userID {
		return lostpet.ErrNotFound
	}
	lp.Status = status
	return nil
}

func (r *MemLostPetRepo) ListByUser(_ context.Context, userID int64) ([]*lostpet.LostPet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*lostpet.LostPet
	for _, lp := range r.byPetID {
		if lp.UserID == userID && lp.Status == lostpet.StatusLost {
			out = append(out, cloneLostPet(lp))
		}
	}
	return out, nil
}

func (r *MemLostPetRepo) ListNearby(_ context.Context, params lostpet.NearbyParams) ([]*lostpet.LostPet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*lostpet.LostPet
	for _, lp := range r.byPetID {
		if lp.Status != lostpet.StatusLost {
			continue
		}
		// Simple Euclidean distance in degrees (good enough for tests; the
		// real repo uses PostGIS ST_DWithin in meters).
		dLo := lp.Lo - params.Lo
		dLa := lp.La - params.La
		// Convert degrees → km very roughly (1° ≈ 111 km). Tests use small
		// offsets so precision doesn't matter.
		distKm := sqrt(dLo*dLo+dLa*dLa) * 111
		if distKm <= params.Radius {
			c := cloneLostPet(lp)
			c.Distance = distKm
			out = append(out, c)
		}
	}
	return out, nil
}

func (r *MemLostPetRepo) Collect(_ context.Context, userID, petID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.collections[fmt.Sprintf("%d:%d", userID, petID)] = true
	return nil
}

func (r *MemLostPetRepo) Uncollect(_ context.Context, userID, petID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	key := fmt.Sprintf("%d:%d", userID, petID)
	if !r.collections[key] {
		return lostpet.ErrNotFound
	}
	delete(r.collections, key)
	return nil
}

func (r *MemLostPetRepo) ListCollections(_ context.Context, userID int64, _, _ float64, _, _ int) ([]*lostpet.LostPet, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*lostpet.LostPet
	for key := range r.collections {
		var uid, pid int64
		fmt.Sscanf(key, "%d:%d", &uid, &pid)
		if uid != userID {
			continue
		}
		if lp, ok := r.byPetID[pid]; ok && lp.Status == lostpet.StatusLost {
			out = append(out, cloneLostPet(lp))
		}
	}
	return out, nil
}

func cloneLostPet(lp *lostpet.LostPet) *lostpet.LostPet {
	out := *lp
	if lp.Photos != nil {
		out.Photos = append([]string(nil), lp.Photos...)
	}
	return &out
}

// sqrt is a tiny stdlib-free sqrt fallback (avoids importing math just for
// one call in ListNearby). Newton's method, 5 iterations — fine for tests.
func sqrt(x float64) float64 {
	if x <= 0 {
		return 0
	}
	z := x
	for i := 0; i < 5; i++ {
		z = z - (z*z-x)/(2*z)
	}
	return z
}

// SeedLost inserts a lost-pet record with a known petID for testing.
func (r *MemLostPetRepo) SeedLost(petID, userID int64, lo, la float64) *lostpet.LostPet {
	r.mu.Lock()
	defer r.mu.Unlock()
	lp := &lostpet.LostPet{
		PetID: petID, UserID: userID, Lo: lo, La: la,
		Status: lostpet.StatusLost, ShareTrack: 1,
	}
	r.byPetID[petID] = lp
	return cloneLostPet(lp)
}

// ============================================================================
// MemDeviceRepo — implements device.Repository
// ============================================================================

type MemDeviceRepo struct {
	mu         sync.Mutex
	byCID      map[string]*device.Collar
	byUser     map[int64][]*device.Collar
	gps        map[int64]*device.GpsPoint     // petID → latest
	track      map[int64][]*device.TrackPoint // petID → points
	pics       map[string]*device.Pic
	picsByUser map[int64][]*device.Pic
	neighbours []*device.Neighbour // test-seeded via SeedNeighbour
}

func newMemDeviceRepo() *MemDeviceRepo {
	return &MemDeviceRepo{
		byCID:      make(map[string]*device.Collar),
		byUser:     make(map[int64][]*device.Collar),
		gps:        make(map[int64]*device.GpsPoint),
		track:      make(map[int64][]*device.TrackPoint),
		pics:       make(map[string]*device.Pic),
		picsByUser: make(map[int64][]*device.Pic),
	}
}

func (r *MemDeviceRepo) Bind(_ context.Context, params device.BindParams) (*device.Collar, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	uid, _ := strconv.ParseInt(params.UserID, 10, 64)
	bat := 0
	net := 2
	c := &device.Collar{
		CID: params.CID, UserID: uid, PetID: params.PetID,
		Mode: 0, Battery: &bat, Visible: 1, Registered: 0, Network: &net,
		Version: "1.0.0", BoundAt: time.Now().Unix(),
	}
	r.byCID[params.CID] = c
	r.byUser[uid] = append(r.byUser[uid], c)
	return cloneCollar(c), nil
}

func (r *MemDeviceRepo) GetByCID(_ context.Context, cid string) (*device.Collar, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if c, ok := r.byCID[cid]; ok {
		return cloneCollar(c), nil
	}
	return nil, device.ErrNotFound
}

func (r *MemDeviceRepo) ListByUser(_ context.Context, userID int64) ([]*device.Collar, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	out := make([]*device.Collar, len(r.byUser[userID]))
	for i, c := range r.byUser[userID] {
		out[i] = cloneCollar(c)
	}
	return out, nil
}

func (r *MemDeviceRepo) SetMode(_ context.Context, cid string, mode int) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	c, ok := r.byCID[cid]
	if !ok {
		return device.ErrNotFound
	}
	c.Mode = mode
	return nil
}

func (r *MemDeviceRepo) SetVisible(_ context.Context, cid string, visible int) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	c, ok := r.byCID[cid]
	if !ok {
		return device.ErrNotFound
	}
	c.Visible = visible
	return nil
}

func (r *MemDeviceRepo) UpdateBattery(_ context.Context, cid string, battery int) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	c, ok := r.byCID[cid]
	if !ok {
		return device.ErrNotFound
	}
	c.Battery = &battery
	return nil
}

func (r *MemDeviceRepo) Unbind(_ context.Context, cid string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	c, ok := r.byCID[cid]
	if !ok {
		return device.ErrNotFound
	}
	delete(r.byCID, cid)
	userList := r.byUser[c.UserID]
	for i, cc := range userList {
		if cc.CID == cid {
			r.byUser[c.UserID] = append(userList[:i], userList[i+1:]...)
			break
		}
	}
	return nil
}

func (r *MemDeviceRepo) GetLatestGps(_ context.Context, petID int64) (*device.GpsPoint, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if g, ok := r.gps[petID]; ok {
		out := *g
		return &out, nil
	}
	return nil, device.ErrNotFound
}

func (r *MemDeviceRepo) ListTrack(_ context.Context, petID int64, sinceTS int64) ([]*device.TrackPoint, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*device.TrackPoint
	for _, tp := range r.track[petID] {
		if tp.TS > sinceTS {
			t := *tp
			out = append(out, &t)
		}
	}
	return out, nil
}

func (r *MemDeviceRepo) InsertPic(_ context.Context, picID string, userID int64, cid string, path string, lo, la float64, ts int64) (*device.Pic, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	p := &device.Pic{
		PicID: picID, UserID: userID, CID: cid, Path: path,
		Location: device.PicLocation{Lo: lo, La: la, TS: ts},
	}
	r.pics[picID] = p
	r.picsByUser[userID] = append(r.picsByUser[userID], p)
	return clonePic(p), nil
}

func (r *MemDeviceRepo) GetPic(_ context.Context, picID string) (*device.Pic, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if p, ok := r.pics[picID]; ok {
		return clonePic(p), nil
	}
	return nil, device.ErrNotFound
}

func (r *MemDeviceRepo) DeletePic(_ context.Context, userID int64, picID string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	p, ok := r.pics[picID]
	if !ok || p.UserID != userID {
		return device.ErrNotFound
	}
	delete(r.pics, picID)
	byUser := r.picsByUser[userID]
	for i, item := range byUser {
		if item.PicID == picID {
			r.picsByUser[userID] = append(byUser[:i], byUser[i+1:]...)
			break
		}
	}
	return nil
}

func (r *MemDeviceRepo) ListPics(_ context.Context, q device.PicQuery) ([]*device.Pic, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var filtered []*device.Pic
	for _, p := range r.picsByUser[q.UserID] {
		if q.CID != "" && p.CID != q.CID {
			continue
		}
		filtered = append(filtered, clonePic(p))
	}
	// Apply pagination (1-based page_num).
	if q.PageSize <= 0 {
		return filtered, nil
	}
	start := (q.PageNum - 1) * q.PageSize
	if start >= len(filtered) {
		return nil, nil
	}
	end := start + q.PageSize
	if end > len(filtered) {
		end = len(filtered)
	}
	return filtered[start:end], nil
}

func (r *MemDeviceRepo) ListNeighbours(_ context.Context, q device.NeighbourQuery) ([]*device.Neighbour, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	// Minimal stub: tests pre-seed neighbours via SeedNeighbour.
	return r.neighbours, nil
}

// SeedNeighbour adds a pre-built neighbour record for ListNeighbours tests.
func (r *MemDeviceRepo) SeedNeighbour(n *device.Neighbour) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.neighbours = append(r.neighbours, n)
}

func cloneCollar(c *device.Collar) *device.Collar {
	out := *c
	return &out
}

func clonePic(p *device.Pic) *device.Pic {
	out := *p
	return &out
}

// SeedCollar inserts a collar with a known CID + owner.
func (r *MemDeviceRepo) SeedCollar(cid string, userID int64, petID string) *device.Collar {
	r.mu.Lock()
	defer r.mu.Unlock()
	bat := 85
	net := 2
	c := &device.Collar{
		CID: cid, UserID: userID, PetID: petID, Mode: 0, Battery: &bat,
		Visible: 1, Registered: 1, Network: &net, Version: "1.0.1", BoundAt: time.Now().Unix(),
	}
	r.byCID[cid] = c
	r.byUser[userID] = append(r.byUser[userID], c)
	return cloneCollar(c)
}

// SeedGps sets the latest GPS point for a pet.
func (r *MemDeviceRepo) SeedGps(petID int64, lo, la float64, cid string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.gps[petID] = &device.GpsPoint{CID: cid, Longitude: lo, Latitude: la, Status: 1, Mode: 1, TS: time.Now().Unix()}
}

// SeedTrack adds track points for a pet (oldest first).
func (r *MemDeviceRepo) SeedTrack(petID int64, points []*device.TrackPoint) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.track[petID] = append(r.track[petID], points...)
}

// SeedPic inserts a pic with a known ID.
func (r *MemDeviceRepo) SeedPic(picID string, userID int64, cid string) *device.Pic {
	r.mu.Lock()
	defer r.mu.Unlock()
	p := &device.Pic{PicID: picID, UserID: userID, CID: cid, Path: "/pic/" + picID + ".png",
		Location: device.PicLocation{Lo: 80.0, La: 71.0, TS: 1640347123}}
	r.pics[picID] = p
	r.picsByUser[userID] = append(r.picsByUser[userID], p)
	return clonePic(p)
}

// ============================================================================
// MemSocialRepo — implements social.Repository
// ============================================================================

type MemSocialRepo struct {
	mu        sync.Mutex
	following map[string]bool // key = petID:friendPetID
	blocked   map[string]bool
}

func newMemSocialRepo() *MemSocialRepo {
	return &MemSocialRepo{
		following: make(map[string]bool),
		blocked:   make(map[string]bool),
	}
}

func (r *MemSocialRepo) Follow(_ context.Context, petID, friendPetID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.following[fmt.Sprintf("%d:%d", petID, friendPetID)] = true
	return nil
}

func (r *MemSocialRepo) Unfollow(_ context.Context, petID, friendPetID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	delete(r.following, fmt.Sprintf("%d:%d", petID, friendPetID))
	return nil
}

func (r *MemSocialRepo) ListFollowing(_ context.Context, petID int64) ([]*social.Follow, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*social.Follow
	for k := range r.following {
		var pid, fpid int64
		fmt.Sscanf(k, "%d:%d", &pid, &fpid)
		if pid == petID {
			out = append(out, &social.Follow{PetID: pid, FriendPetID: fpid})
		}
	}
	return out, nil
}

func (r *MemSocialRepo) ListFollowers(_ context.Context, petID int64) ([]*social.Follow, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*social.Follow
	for k := range r.following {
		var pid, fpid int64
		fmt.Sscanf(k, "%d:%d", &pid, &fpid)
		if fpid == petID {
			out = append(out, &social.Follow{PetID: fpid, FriendPetID: pid})
		}
	}
	return out, nil
}

func (r *MemSocialRepo) Block(_ context.Context, petID, blockedPetID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.blocked[fmt.Sprintf("%d:%d", petID, blockedPetID)] = true
	return nil
}

func (r *MemSocialRepo) Unblock(_ context.Context, petID, blockedPetID int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	delete(r.blocked, fmt.Sprintf("%d:%d", petID, blockedPetID))
	return nil
}

func (r *MemSocialRepo) ListBlocked(_ context.Context, petID int64) ([]*social.Block, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*social.Block
	for k := range r.blocked {
		var pid, bpid int64
		fmt.Sscanf(k, "%d:%d", &pid, &bpid)
		if pid == petID {
			out = append(out, &social.Block{PetID: pid, BlockedPetID: bpid})
		}
	}
	return out, nil
}

// ============================================================================
// MemChatRepo — implements chat.Repository
// ============================================================================

type MemChatRepo struct {
	mu        sync.Mutex
	msgs      []*chat.Message // all messages in send order
	byID      map[string]*chat.Message
	delivered map[string]bool
}

func newMemChatRepo() *MemChatRepo {
	return &MemChatRepo{
		byID:      make(map[string]*chat.Message),
		delivered: make(map[string]bool),
	}
}

func (r *MemChatRepo) SendMessage(_ context.Context, msg chat.Message) (string, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if msg.MID == "" {
		msg.MID = "msg-" + strconv.Itoa(len(r.msgs)+1)
	}
	msg.TS = time.Now().UnixMilli()
	r.msgs = append(r.msgs, &msg)
	r.byID[msg.MID] = &msg
	// Default: not delivered (recipient offline). The service layer marks
	// delivered via MarkDelivered when the hub reports online delivery.
	return msg.MID, nil
}

func (r *MemChatRepo) GetChatList(_ context.Context, userID int64, _ string, _ int64, _, _ int) ([]*chat.Dialog, int, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	seen := make(map[string]bool)
	var out []*chat.Dialog
	for i := len(r.msgs) - 1; i >= 0; i-- {
		m := r.msgs[i]
		var peerID int64
		if m.Sender.UserID == userID {
			peerID = m.Recipient.UserID
		} else if m.Recipient.UserID == userID {
			peerID = m.Sender.UserID
		} else {
			continue
		}
		key := fmt.Sprintf("%d:%d", userID, peerID)
		if seen[key] {
			continue
		}
		seen[key] = true
		out = append(out, &chat.Dialog{
			Sender:    m.Sender,
			Recipient: m.Recipient,
			LatestMsg: fmt.Sprintf("%v", m.Msg),
			TS:        m.TS,
		})
	}
	return out, 1, nil
}

func (r *MemChatRepo) GetDialog(_ context.Context, sender, recipient chat.Participant, _ int64, size int, _ string) ([]*chat.Message, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*chat.Message
	for i := len(r.msgs) - 1; i >= 0 && len(out) < size; i-- {
		m := r.msgs[i]
		if (m.Sender.UserID == sender.UserID && m.Recipient.UserID == recipient.UserID) ||
			(m.Sender.UserID == recipient.UserID && m.Recipient.UserID == sender.UserID) {
			out = append(out, m)
		}
	}
	return out, nil
}

func (r *MemChatRepo) ListUndelivered(_ context.Context, userID int64) ([]*chat.Message, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*chat.Message
	for _, m := range r.msgs {
		if m.Recipient.UserID == userID && !r.delivered[m.MID] {
			out = append(out, m)
		}
	}
	return out, nil
}

func (r *MemChatRepo) MarkDelivered(_ context.Context, mid string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.delivered[mid] = true
	return nil
}

// ============================================================================
// MemNotifyRepo — implements notify.Repository
// ============================================================================

type MemNotifyRepo struct {
	mu   sync.Mutex
	msgs []*notify.PushMessage // each tagged with pid via the pushPID field below
	pids []string
}

func newMemNotifyRepo() *MemNotifyRepo {
	return &MemNotifyRepo{}
}

func (r *MemNotifyRepo) SavePushMessage(_ context.Context, pid string, _ int64, msg notify.PushMessage, ts int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	msg.TS = ts
	r.msgs = append(r.msgs, &msg)
	r.pids = append(r.pids, pid)
	return nil
}

func (r *MemNotifyRepo) ListPushMessages(_ context.Context, pid string, page, size int) ([]*notify.PushMessage, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if page <= 0 {
		page = 1
	}
	if size <= 0 {
		size = 10
	}
	start := (page - 1) * size
	var out []*notify.PushMessage
	count := 0
	for i, m := range r.msgs {
		if r.pids[i] != pid {
			continue
		}
		if count >= start && count < start+size {
			out = append(out, m)
		}
		count++
	}
	return out, nil
}

// ============================================================================
// MemConfigRepo — implements config.Repository (only the first 2 methods matter
// for /v1/conf/{userid}; the List* methods are owned by dedicated modules).
// ============================================================================

type MemConfigRepo struct {
	mu  sync.Mutex
	cfg map[int64]*userconfig.UserConfig
}

func newMemConfigRepo() *MemConfigRepo {
	return &MemConfigRepo{cfg: make(map[int64]*userconfig.UserConfig)}
}

func (r *MemConfigRepo) GetUserConfig(_ context.Context, userID int64) (*userconfig.UserConfig, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if c, ok := r.cfg[userID]; ok {
		out := *c
		return &out, nil
	}
	// Default config per API.md §21.
	return &userconfig.UserConfig{Lang: "en_US", Measure: 1, RecvOffical: 1, RecvChat: 1}, nil
}

func (r *MemConfigRepo) UpdateUserConfig(_ context.Context, userID int64, cfg userconfig.UserConfig) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	c := cfg
	r.cfg[userID] = &c
	return nil
}

func (r *MemConfigRepo) ListAvatars(_ context.Context) ([]*userconfig.Avatar, error) {
	return nil, nil
}
func (r *MemConfigRepo) ListBreeds(_ context.Context, _ string) (map[int][]*userconfig.Breed, error) {
	return nil, nil
}
func (r *MemConfigRepo) ListZones(_ context.Context) ([]*userconfig.Zone, error) {
	return nil, nil
}

// ============================================================================
// MemUploadStore — implements upload.Storage (in-memory, no disk I/O)
// ============================================================================

type MemUploadStore struct {
	mu    sync.Mutex
	files map[string][]byte // relPath → content
}

func newMemUploadStore() *MemUploadStore {
	return &MemUploadStore{files: make(map[string][]byte)}
}

// Save implements upload.Storage.Save. It reads the content into memory and
// stores it under "<subDir>/<filename>", returning the root-relative path.
func (s *MemUploadStore) Save(_ context.Context, subDir, filename string, r io.Reader) (string, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	content, err := io.ReadAll(r)
	if err != nil {
		return "", err
	}
	rel := subDir + "/" + filename
	s.files[rel] = content
	return rel, nil
}

func (s *MemUploadStore) Delete(_ context.Context, relPath string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.files, relPath)
	return nil
}

// FileContent returns the stored bytes for a root-relative path (test helper).
func (s *MemUploadStore) FileContent(relPath string) []byte {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.files[relPath]
}

// ============================================================================
// MemZoneRepo — implements zone.Repository
// ============================================================================

type MemZoneRepo struct {
	mu    sync.Mutex
	zones []zone.Zone
}

func newMemZoneRepo() *MemZoneRepo {
	return &MemZoneRepo{zones: []zone.Zone{
		{ID: 1, Zone: "1", En: "USA", Zh: "美国"},
		{ID: 86, Zone: "86", En: "China", Zh: "中国"},
	}}
}

func (r *MemZoneRepo) List(_ context.Context) ([]zone.Zone, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	out := make([]zone.Zone, len(r.zones))
	copy(out, r.zones)
	return out, nil
}

// ============================================================================
// MemBreedRepo — implements breed.Repository
// ============================================================================

type MemBreedRepo struct {
	mu     sync.Mutex
	breeds []breed.Breed
}

func newMemBreedRepo() *MemBreedRepo {
	return &MemBreedRepo{breeds: []breed.Breed{
		{ID: 1, Family: 0, BreedZh: "阿比西尼亚猫", BreedEn: "Abyssinian"},
		{ID: 47, Family: 1, BreedZh: "艾芬笃宾犬", BreedEn: "Affenpinscher"},
	}}
}

func (r *MemBreedRepo) List(_ context.Context) ([]breed.Breed, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	out := make([]breed.Breed, len(r.breeds))
	copy(out, r.breeds)
	return out, nil
}

// ============================================================================
// MemAvatarRepo — implements avatar.Repository
// ============================================================================

type MemAvatarRepo struct {
	mu      sync.Mutex
	avatars []avatar.Avatar
}

func newMemAvatarRepo() *MemAvatarRepo {
	return &MemAvatarRepo{avatars: []avatar.Avatar{
		{ID: 1, Category: "cat", Path: "/avt/official/cat1.png"},
		{ID: 2, Category: "cat", Path: "/avt/official/cat2.png"},
	}}
}

func (r *MemAvatarRepo) List(_ context.Context) ([]avatar.Avatar, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	out := make([]avatar.Avatar, len(r.avatars))
	copy(out, r.avatars)
	return out, nil
}

// ============================================================================
// StubVCodeStore — implements auth/user/device VCodeChecker + sms.CodeStore
// ============================================================================

// StubVCodeStore is a deterministic vcode store. Tests call Store(target, code)
// to pre-load a code, then the service layer's CheckAndConsume validates it.
// The last stored code for each target wins; consumption is one-shot.
type StubVCodeStore struct {
	mu    sync.Mutex
	codes map[string]string // target → code
}

func newStubVCodeStore() *StubVCodeStore {
	return &StubVCodeStore{codes: make(map[string]string)}
}

// Store implements sms.CodeStore.Store.
func (s *StubVCodeStore) Store(_ context.Context, target, code string, _ time.Duration) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.codes[target] = code
	return nil
}

// CheckAndConsume implements auth/user/device VCodeChecker.
func (s *StubVCodeStore) CheckAndConsume(_ context.Context, target, code string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	stored, ok := s.codes[target]
	if !ok || stored != code {
		return fmt.Errorf("invalid vcode")
	}
	delete(s.codes, target)
	return nil
}

// SeedVCode pre-loads a known vcode for a target (test helper).
func (s *StubVCodeStore) SeedVCode(target, code string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.codes[target] = code
}

// ============================================================================
// StubFCMClient — implements notify.FCMClient (captures Send calls)
// ============================================================================

type StubFCMClient struct {
	mu    sync.Mutex
	calls []FCMCall
}

type FCMCall struct {
	Token string
	Msg   notify.PushMessage
}

func newStubFCMClient() *StubFCMClient { return &StubFCMClient{} }

func (s *StubFCMClient) Send(_ context.Context, token string, msg notify.PushMessage) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.calls = append(s.calls, FCMCall{Token: token, Msg: msg})
	return nil
}

// Calls returns a snapshot of captured Send calls (test helper).
func (s *StubFCMClient) Calls() []FCMCall {
	s.mu.Lock()
	defer s.mu.Unlock()
	out := make([]FCMCall, len(s.calls))
	copy(out, s.calls)
	return out
}

// ============================================================================
// Stub SMS / email senders + limiter (for sms.Service)
// ============================================================================

type stubSMSSender struct{}

func (stubSMSSender) Send(_ context.Context, _, _ string) error { return nil }

type stubEmailSender struct{}

func (stubEmailSender) Send(_ context.Context, _, _ string) error { return nil }

type stubLimiter struct{}

func (stubLimiter) Allow(_ context.Context, _ string, _ int, _ time.Duration) (bool, error) {
	return true, nil
}

func (stubLimiter) Reset(_ context.Context, _ string) error { return nil }
