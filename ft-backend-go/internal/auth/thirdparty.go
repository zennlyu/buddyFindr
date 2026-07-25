package auth

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"time"
)

// ThirdPartyVerifier verifies a client-supplied access token against the
// provider and returns the provider's stable user ID (the `sub` claim).
//
// 修复 PROJECT_REVIEW.md 问题3: 旧代码用 thirdAccessToken 本身作为查找键，
// 每次登录 token 不同 → 每次创建新用户，老账号找不回。
// 正确做法：调用平台 API 校验 token 并获取用户唯一 ID（FB/Google 的 sub）。
type ThirdPartyVerifier interface {
	// Verify returns the provider's stable user ID for the given token.
	Verify(ctx context.Context, accessToken string) (providerUserID string, err error)
}

// ---- Facebook ----

// facebookVerifier calls the FB Graph API debug_token endpoint to validate
// the access token and extract the user's FB-scoped ID (sub).
type facebookVerifier struct {
	appID     string
	appSecret string
	client    *http.Client
}

// NewFacebookVerifier constructs a Facebook token verifier.
// appID/appSecret come from env (问题4: 绝不硬编码).
func NewFacebookVerifier(appID, appSecret string) ThirdPartyVerifier {
	return &facebookVerifier{
		appID:     appID,
		appSecret: appSecret,
		client:    &http.Client{Timeout: 10 * time.Second},
	}
}

func (f *facebookVerifier) Verify(ctx context.Context, accessToken string) (string, error) {
	// Exchange / debug_token: GET /debug_token?input_token=...&access_token=app_id|app_secret
	url := fmt.Sprintf(
		"https://graph.facebook.com/debug_token?input_token=%s&access_token=%s|%s",
		accessToken, f.appID, f.appSecret,
	)
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return "", err
	}
	resp, err := f.client.Do(req)
	if err != nil {
		return "", fmt.Errorf("facebook verify: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("facebook verify: status %d", resp.StatusCode)
	}
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}
	var dbg struct {
		Data struct {
			IsValid bool   `json:"is_valid"`
			UserID  string `json:"user_id"` // FB-scoped user ID = sub equivalent
		} `json:"data"`
	}
	if err := json.Unmarshal(body, &dbg); err != nil {
		return "", err
	}
	if !dbg.Data.IsValid || dbg.Data.UserID == "" {
		return "", fmt.Errorf("facebook token invalid")
	}
	return dbg.Data.UserID, nil
}

// ---- Google ----

// googleVerifier calls the Google tokeninfo endpoint to validate the ID token
// and extract the `sub` claim (Google's stable user ID).
type googleVerifier struct {
	clientID string
	client   *http.Client
}

// NewGoogleVerifier constructs a Google token verifier.
// clientID comes from env (问题4).
func NewGoogleVerifier(clientID string) ThirdPartyVerifier {
	return &googleVerifier{
		clientID: clientID,
		client:   &http.Client{Timeout: 10 * time.Second},
	}
}

func (g *googleVerifier) Verify(ctx context.Context, idToken string) (string, error) {
	url := fmt.Sprintf("https://oauth2.googleapis.com/tokeninfo?id_token=%s", idToken)
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return "", err
	}
	resp, err := g.client.Do(req)
	if err != nil {
		return "", fmt.Errorf("google verify: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("google verify: status %d", resp.StatusCode)
	}
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}
	var info struct {
		Audience string `json:"aud"`
		Subject  string `json:"sub"` // stable Google user ID
	}
	if err := json.Unmarshal(body, &info); err != nil {
		return "", err
	}
	// Verify audience matches our client ID (prevent token replay across apps).
	if g.clientID != "" && info.Audience != g.clientID {
		return "", fmt.Errorf("google token audience mismatch")
	}
	if info.Subject == "" {
		return "", fmt.Errorf("google token missing sub")
	}
	return info.Subject, nil
}

// NewThirdPartyVerifier selects the verifier for the given channel.
func NewThirdPartyVerifier(channel ThirdPartyChannel, fbAppID, fbAppSecret, googleClientID string) (ThirdPartyVerifier, error) {
	switch channel {
	case ChannelFacebook:
		return NewFacebookVerifier(fbAppID, fbAppSecret), nil
	case ChannelGoogle:
		return NewGoogleVerifier(googleClientID), nil
	default:
		return nil, fmt.Errorf("unsupported third-party channel: %d", channel)
	}
}
