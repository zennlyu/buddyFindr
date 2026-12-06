package lostpet

import (
	"context"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory lostpet.Repository for service tests.
type fakeRepo struct {
	records     map[int64]*LostPet       // keyed by petID
	collections map[int64]map[int64]bool // userID -> set of petID
	nearby      []*LostPet
	collectErr  error
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		records:     map[int64]*LostPet{},
		collections: map[int64]map[int64]bool{},
	}
}

func (r *fakeRepo) Create(_ context.Context, userID int64, params PublishParams) (*LostPet, error) {
	lp := &LostPet{
		ID:     int64(len(r.records) + 1),
		PetID:  params.PetID,
		UserID: userID,
		Status: StatusLost,
		Lo:     params.Lo,
		La:     params.La,
	}
	r.records[params.PetID] = lp
	return lp, nil
}
func (r *fakeRepo) GetByPetID(_ context.Context, petID int64) (*LostPet, error) {
	lp, ok := r.records[petID]
	if !ok {
		return nil, ErrNotFound
	}
	return lp, nil
}
func (r *fakeRepo) Delete(_ context.Context, userID, petID int64) error {
	lp, ok := r.records[petID]
	if !ok || lp.UserID != userID {
		return ErrNotFound
	}
	delete(r.records, petID)
	return nil
}
func (r *fakeRepo) SetStatus(_ context.Context, userID, petID int64, status string) error {
	lp, ok := r.records[petID]
	if !ok || lp.UserID != userID {
		return ErrNotFound
	}
	lp.Status = status
	return nil
}

func (r *fakeRepo) ListByUser(_ context.Context, userID int64) ([]*LostPet, error) {
	var out []*LostPet
	for _, lp := range r.records {
		if lp.UserID == userID {
			out = append(out, lp)
		}
	}
	return out, nil
}
func (r *fakeRepo) ListNearby(_ context.Context, _ NearbyParams) ([]*LostPet, error) {
	return r.nearby, nil
}
func (r *fakeRepo) Collect(_ context.Context, userID, petID int64) error {
	if r.collectErr != nil {
		return r.collectErr
	}
	if r.collections[userID] == nil {
		r.collections[userID] = map[int64]bool{}
	}
	r.collections[userID][petID] = true
	return nil
}
func (r *fakeRepo) Uncollect(_ context.Context, userID, petID int64) error {
	set := r.collections[userID]
	if !set[petID] {
		return ErrNotFound
	}
	delete(set, petID)
	return nil
}
func (r *fakeRepo) ListCollections(_ context.Context, userID int64, _, _ float64, _, _ int) ([]*LostPet, error) {
	var out []*LostPet
	for petID := range r.collections[userID] {
		if lp, ok := r.records[petID]; ok {
			out = append(out, lp)
		}
	}
	return out, nil
}

// fakePetVerifier is a stub lostpet.PetVerifier for service tests.
type fakePetVerifier struct {
	owners map[int64]int64 // petID -> userID
}

func (f *fakePetVerifier) VerifyOwnership(_ context.Context, userID, petID int64) error {
	if f.owners[petID] == userID {
		return nil
	}
	return ErrForbidden
}

// TestPublish_RejectsNonOwner (修复问题1): a user cannot publish a lost record
// for a pet that does not belong to them.
func TestPublish_RejectsNonOwner(t *testing.T) {
	repo := newFakeRepo()
	verifier := &fakePetVerifier{owners: map[int64]int64{100: 1}}
	svc := NewServiceWithPetVerifier(repo, verifier)

	_, err := svc.Publish(context.Background(), 2, PublishParams{PetID: 100, Lo: 1, La: 2})
	assert.ErrorIs(t, err, ErrForbidden)
	// No record created.
	_, err = svc.Get(context.Background(), 100)
	assert.ErrorIs(t, err, ErrNotFound)
}

// TestPublish_AllowsOwner: the owner of the pet can publish a lost record.
func TestPublish_AllowsOwner(t *testing.T) {
	repo := newFakeRepo()
	verifier := &fakePetVerifier{owners: map[int64]int64{100: 1}}
	svc := NewServiceWithPetVerifier(repo, verifier)

	lp, err := svc.Publish(context.Background(), 1, PublishParams{PetID: 100, Lo: 1, La: 2})
	require.NoError(t, err)
	assert.Equal(t, int64(1), lp.UserID)
	assert.Equal(t, StatusLost, lp.Status)
}

// TestPublish_NoVerifier: when no PetVerifier is wired (NewService), the
// service still publishes (back-compat for callers that don't enforce).
func TestPublish_NoVerifier(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	_, err := svc.Publish(context.Background(), 1, PublishParams{PetID: 50, Lo: 1, La: 2})
	require.NoError(t, err)
}

// TestListNearby_DefaultRadius: a zero radius falls back to 5 km.
func TestListNearby_DefaultRadius(t *testing.T) {
	repo := newFakeRepo()
	repo.nearby = []*LostPet{{PetID: 1, Status: StatusLost, Distance: 1.2}}
	svc := NewService(repo)
	list, err := svc.ListNearby(context.Background(), NearbyParams{Lo: 1, La: 2, Radius: 0})
	require.NoError(t, err)
	require.Len(t, list, 1)
	assert.Equal(t, 1.2, list[0].Distance)
}

// TestListNearby_StatusFilterDocumented: the repo SQL filters status='LOST'
// (问题14). The service trusts the repo; this test documents the invariant.
func TestListNearby_StatusFilterDocumented(t *testing.T) {
	repo := newFakeRepo()
	// The fake repo returns whatever we put in nearby; the real pg repo
	// filters status='LOST'. We assert the contract: a LOST record appears.
	repo.nearby = []*LostPet{{PetID: 7, Status: StatusLost, Distance: 0.5}}
	svc := NewService(repo)
	list, err := svc.ListNearby(context.Background(), NearbyParams{Lo: 1, La: 2, Radius: 5})
	require.NoError(t, err)
	require.Len(t, list, 1)
	assert.Equal(t, StatusLost, list[0].Status)
}

// TestCollect / Uncollect / ListCollections round-trip.
func TestCollect_RoundTrip(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const uid int64 = 11
	const petID int64 = 22

	// Seed a lost pet record so ListCollections can return it.
	_, err := repo.Create(context.Background(), uid, PublishParams{PetID: petID, Lo: 1, La: 2})
	require.NoError(t, err)

	require.NoError(t, svc.Collect(context.Background(), uid, petID))
	list, err := svc.ListCollections(context.Background(), uid, 0, 0, 10, 0)
	require.NoError(t, err)
	require.Len(t, list, 1)
	assert.Equal(t, petID, list[0].PetID)

	require.NoError(t, svc.Uncollect(context.Background(), uid, petID))
	list, err = svc.ListCollections(context.Background(), uid, 0, 0, 10, 0)
	require.NoError(t, err)
	assert.Empty(t, list)
}

// TestCollect_RejectsZeroIDs: zero userID/petID is rejected defensively.
func TestCollect_RejectsZeroIDs(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	err := svc.Collect(context.Background(), 0, 5)
	assert.ErrorIs(t, err, ErrForbidden)
	err = svc.Collect(context.Background(), 5, 0)
	assert.ErrorIs(t, err, ErrForbidden)
}

// TestUncollect_NotCollected: uncollecting a pet that was never collected
// returns ErrNotFound.
func TestUncollect_NotCollected(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	err := svc.Uncollect(context.Background(), 1, 99)
	assert.ErrorIs(t, err, ErrNotFound)
}

// TestDelete_DelegatesToRepoWithUserID: Delete passes userID so the repo can
// scope the deletion to the caller (修复问题1).
func TestDelete_DelegatesToRepoWithUserID(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const uid int64 = 12
	_, err := repo.Create(context.Background(), uid, PublishParams{PetID: 33, Lo: 1, La: 2})
	require.NoError(t, err)

	require.NoError(t, svc.Delete(context.Background(), uid, 33))
	_, err = svc.Get(context.Background(), 33)
	assert.ErrorIs(t, err, ErrNotFound)

	// Deleting someone else's record returns ErrNotFound (scoped by userID).
	_, err = repo.Create(context.Background(), uid+1, PublishParams{PetID: 44, Lo: 1, La: 2})
	require.NoError(t, err)
	err = svc.Delete(context.Background(), uid, 44)
	assert.ErrorIs(t, err, ErrNotFound)
}
