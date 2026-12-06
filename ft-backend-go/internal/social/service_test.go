package social

import (
	"context"
	"errors"
	"net/http"
	"testing"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

type fakeRepo struct {
	follows  map[[2]int64]bool
	blocks   map[[2]int64]bool
	followed int
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		follows: map[[2]int64]bool{},
		blocks:  map[[2]int64]bool{},
	}
}

func (r *fakeRepo) Follow(_ context.Context, petID, friendPetID int64) error {
	r.follows[[2]int64{petID, friendPetID}] = true
	r.followed++
	return nil
}
func (r *fakeRepo) Unfollow(_ context.Context, petID, friendPetID int64) error {
	delete(r.follows, [2]int64{petID, friendPetID})
	return nil
}
func (r *fakeRepo) ListFollowing(_ context.Context, petID int64) ([]*Follow, error) {
	return nil, nil
}
func (r *fakeRepo) ListFollowers(_ context.Context, petID int64) ([]*Follow, error) {
	return nil, nil
}
func (r *fakeRepo) Block(_ context.Context, petID, blockedPetID int64) error {
	r.blocks[[2]int64{petID, blockedPetID}] = true
	return nil
}
func (r *fakeRepo) Unblock(_ context.Context, petID, blockedPetID int64) error {
	delete(r.blocks, [2]int64{petID, blockedPetID})
	return nil
}
func (r *fakeRepo) ListBlocked(_ context.Context, petID int64) ([]*Block, error) {
	return nil, nil
}

func TestFollowRejectsSelf(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	err := svc.Follow(context.Background(), 7, 7)
	if !errors.Is(err, ErrSelfTarget) {
		t.Fatalf("err = %v, want ErrSelfTarget", err)
	}
	var appErr *httpserver.AppError
	if !errors.As(err, &appErr) || appErr.Code != http.StatusBadRequest {
		t.Fatalf("self-follow must map to 400, got %#v", err)
	}
	if repo.followed != 0 {
		t.Fatal("repository must not be called for a self-follow")
	}
}

func TestFollowAndUnfollow(t *testing.T) {
	repo := newFakeRepo()
	svc := NewService(repo)
	ctx := context.Background()
	if err := svc.Follow(ctx, 1, 2); err != nil {
		t.Fatalf("follow: %v", err)
	}
	if !repo.follows[[2]int64{1, 2}] {
		t.Fatal("follow not persisted")
	}
	if err := svc.Unfollow(ctx, 1, 2); err != nil {
		t.Fatalf("unfollow: %v", err)
	}
	if repo.follows[[2]int64{1, 2}] {
		t.Fatal("unfollow not persisted")
	}
}

func TestBlockRejectsSelf(t *testing.T) {
	svc := NewService(newFakeRepo())
	if err := svc.Block(context.Background(), 3, 3); !errors.Is(err, ErrSelfTarget) {
		t.Fatalf("err = %v, want ErrSelfTarget", err)
	}
}
