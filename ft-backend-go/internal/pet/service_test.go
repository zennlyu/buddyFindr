package pet

import (
	"context"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory pet.Repository for service tests.
type fakeRepo struct {
	byID    map[int64]*Pet
	deleted map[int64]bool
	status  map[int64]string
	created map[int64]*Pet // last created pet per userID
	updated map[int64]*Pet // last updated pet
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		byID:    map[int64]*Pet{},
		deleted: map[int64]bool{},
		status:  map[int64]string{},
		created: map[int64]*Pet{},
		updated: map[int64]*Pet{},
	}
}

func (r *fakeRepo) Create(_ context.Context, userID int64, params CreatePetParams) (*Pet, error) {
	p := &Pet{ID: nextID(r.byID), UserID: userID, Name: params.Name, Family: params.Family, Status: ""}
	r.byID[p.ID] = p
	r.created[userID] = p
	return p, nil
}
func (r *fakeRepo) GetByID(_ context.Context, id int64) (*Pet, error) {
	p, ok := r.byID[id]
	if !ok {
		return nil, ErrNotFound
	}
	return p, nil
}
func (r *fakeRepo) ListByUser(_ context.Context, userID int64) ([]*Pet, error) {
	var out []*Pet
	for _, p := range r.byID {
		if p.UserID == userID {
			out = append(out, p)
		}
	}
	return out, nil
}
func (r *fakeRepo) Update(_ context.Context, id int64, params CreatePetParams) (*Pet, error) {
	p, ok := r.byID[id]
	if !ok {
		return nil, ErrNotFound
	}
	p.Name = params.Name
	p.Family = params.Family
	r.updated[id] = p
	return p, nil
}
func (r *fakeRepo) UpdateStatus(_ context.Context, id int64, status string) error {
	if _, ok := r.byID[id]; !ok {
		return ErrNotFound
	}
	r.status[id] = status
	return nil
}
func (r *fakeRepo) Delete(_ context.Context, id int64) error {
	if _, ok := r.byID[id]; !ok {
		return ErrNotFound
	}
	r.deleted[id] = true
	delete(r.byID, id)
	return nil
}

func nextID(byID map[int64]*Pet) int64 {
	var max int64
	for id := range byID {
		if id > max {
			max = id
		}
	}
	return max + 1
}

// TestUpdate_RejectsNonOwner (修复问题1): a user that does not own the pet
// cannot update it; the service returns ErrForbidden.
func TestUpdate_RejectsNonOwner(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const owner int64 = 1
	const other int64 = 2
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Rex", Family: 1})
	require.NoError(t, err)

	_, err = svc.Update(context.Background(), other, p.ID, CreatePetParams{Name: "Hacked", Family: 1})
	assert.ErrorIs(t, err, ErrForbidden)
	// Name must be unchanged.
	got, err := svc.Get(context.Background(), p.ID)
	require.NoError(t, err)
	assert.Equal(t, "Rex", got.Name)
}

// TestUpdate_AllowsOwner: the owner can update their own pet.
func TestUpdate_AllowsOwner(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const owner int64 = 3
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Old", Family: 0})
	require.NoError(t, err)

	updated, err := svc.Update(context.Background(), owner, p.ID, CreatePetParams{Name: "New", Family: 0})
	require.NoError(t, err)
	assert.Equal(t, "New", updated.Name)
}

type fakeVCode struct{ want string }

func (f fakeVCode) CheckAndConsume(_ context.Context, _, code string) error {
	if f.want != "" && code != f.want {
		return ErrInvalidVCode
	}
	return nil
}

type fakeLookup struct{}

func (fakeLookup) ContactTarget(context.Context, int64) (string, error) {
	return "owner@example.com", nil
}

// TestDelete_RejectsNonOwner: only the owner can delete the pet.
func TestDelete_RejectsNonOwner(t *testing.T) {
	repo := newFakeRepo()
	svc := NewServiceWithVCode(repo, fakeVCode{}, fakeLookup{})
	const owner int64 = 4
	const other int64 = 5
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Pet", Family: 0})
	require.NoError(t, err)

	err = svc.Delete(context.Background(), other, p.ID, "123456")
	assert.ErrorIs(t, err, ErrForbidden)
	// Pet still exists.
	_, err = svc.Get(context.Background(), p.ID)
	require.NoError(t, err)
}

// TestDelete_AllowsOwner: the owner can delete the pet.
func TestDelete_AllowsOwner(t *testing.T) {
	repo := newFakeRepo()
	svc := NewServiceWithVCode(repo, fakeVCode{}, fakeLookup{})
	const owner int64 = 6
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Doomed", Family: 0})
	require.NoError(t, err)

	require.NoError(t, svc.Delete(context.Background(), owner, p.ID, "123456"))
	_, err = svc.Get(context.Background(), p.ID)
	assert.ErrorIs(t, err, ErrNotFound)
}

// TestDelete_RequiresVCode: deletion needs a non-empty confirmation code.
func TestDelete_RequiresVCode(t *testing.T) {
	repo := newFakeRepo()
	svc := NewServiceWithVCode(repo, fakeVCode{}, fakeLookup{})
	const owner int64 = 7
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Guarded", Family: 0})
	require.NoError(t, err)

	assert.ErrorIs(t, svc.Delete(context.Background(), owner, p.ID, ""), ErrInvalidVCode)
	_, err = svc.Get(context.Background(), p.ID)
	require.NoError(t, err)
}

// TestUpdateStatus_RejectsNonOwner: status mutation requires ownership.
func TestUpdateStatus_RejectsNonOwner(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const owner int64 = 7
	const other int64 = 8
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Pet", Family: 0})
	require.NoError(t, err)

	err = svc.UpdateStatus(context.Background(), other, p.ID, "mating")
	assert.ErrorIs(t, err, ErrForbidden)
	assert.Empty(t, repo.status[p.ID])
}

// TestVerifyOwnership_OwnerOK / NonOwnerRejected: cross-module ownership check
// used by lostpet.Publish before publishing a lost record for a pet.
func TestVerifyOwnership(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	const owner int64 = 9
	const other int64 = 10
	p, err := svc.Create(context.Background(), owner, CreatePetParams{Name: "Pet", Family: 0})
	require.NoError(t, err)

	require.NoError(t, svc.VerifyOwnership(context.Background(), owner, p.ID))
	err = svc.VerifyOwnership(context.Background(), other, p.ID)
	assert.ErrorIs(t, err, ErrForbidden)
}

// TestVerifyOwnership_NotFound: a non-existent pet returns ErrNotFound.
func TestVerifyOwnership_NotFound(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	err := svc.VerifyOwnership(context.Background(), 1, 9999)
	assert.ErrorIs(t, err, ErrNotFound)
}
