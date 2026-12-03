# Conduit — agent guide

The RealWorld "Conduit" app: a Go API (`api/`) and a React + TypeScript client (`web/`), built to the API contract
in `spec/`. Terms are defined in `GLOSSARY.md`.

## Commands

| Task | Command |
|---|---|
| Every check a change must pass | `make verify` (gofmt, `go vet`, `go test ./...`; `tsc --noEmit`, Jest) |
| The API contract | `make contract` (builds the API, starts it on a throwaway database, runs `spec/hurl/*.hurl`) |
| One contract file | `sh spec/run-contract.sh spec/hurl/articles.hurl` |
| Go tests for one package | `cd api && go test ./articles -run TestName` |
| Jest for one file | `cd web && yarn -s jest --coverage=false src/shared/lib/x.test.ts` |
| Run the API | `make run` (port 8080, fresh SQLite file) |

## Layout

```text
api/hello.go         main: Migrate (AutoMigrate per model) and route registration
api/users/           users, profiles, follows, auth middleware, JWT
api/articles/        articles, tags, favorites, comments
api/common/          database (common.GetDB), errors (common.NewError, NewValidatorError), Bind, tokens
web/src/app/         React entry, router, layout
web/src/pages/<page>/ one folder per page: *.ui.tsx, *.loader.ts, actions/, *.state.ts
web/src/shared/lib/  pure helpers (put new ones here, with a *.test.ts beside them)
web/src/shared/api/generated/  API client generated from spec/openapi.yml; committed; do not edit by hand
spec/openapi.yml     the API contract; spec/hurl/ its executable tests
```

## API rules

- Route order in `hello.go` decides auth: groups registered before `v1.Use(users.AuthMiddleware(true))` allow
  anonymous calls (the current user is set when a token is sent); groups after it require a token (401 without).
  A new endpoint goes in the matching register function in `routers.go` and the right group.
- A new model needs `db.AutoMigrate(&Model{})` in `Migrate` (`hello.go`), or its table never exists.
- Errors are always `{"errors": {"<field>": ["<message>"]}}`: `common.NewError("field", err)` or
  `common.NewValidatorError(err)` for binding errors. Status codes: 401 no or bad token, 403 not the owner,
  404 unknown resource, 409 duplicate (username, email), 422 invalid input.
- The contract asserts the exact field count of every user, profile, article and comment object. Never add a field
  to an existing response shape; put new data in a new endpoint or a new query parameter.
- Deletion is soft (GORM `DeletedAt`): queries skip deleted rows unless you call `Unscoped()`.
- Article lists order by `created_at DESC`; `limit` defaults to 20, `offset` to 0.

## Web rules

- Imports use the aliases `~app/`, `~pages/`, `~shared/` (see `tsconfig.json` and `jest.config.js`).
- Jest picks up `src/**/*.{test,spec}.{ts,tsx}`; it runs through Babel, so type errors only show in `tsc`.

## Tests

- Go tests use a throwaway SQLite database (`common.TestDBInit`, `TestDBFree`); keep new tests in the package's
  `unit_test.go` style.
- When you change behaviour an existing test asserts, change the test in the same commit and say why.
