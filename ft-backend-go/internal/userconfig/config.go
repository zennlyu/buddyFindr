// Package userconfig implements user configuration (lang/measure/push prefs),
// system avatars, breeds, and zones lookups.
//
// Application-wide configuration (HTTP addr, JWT secrets, DB DSN, etc.) is
// handled by the internal/configapp package, which is parsed from environment
// variables in cmd/api and passed down to internal packages.
package userconfig
