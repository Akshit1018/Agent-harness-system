# Go Rules

Load when: `go.mod` present.

---

## Errors — Always handle, never ignore

```go
// ❌ Silently ignored
result, _ := fetchUser(id)

// ❌ Panic on error (not for production)
result, err := fetchUser(id)
if err != nil {
    panic(err)
}

// ✅ Handle and wrap
result, err := fetchUser(id)
if err != nil {
    return nil, fmt.Errorf("fetchUser(%s): %w", id, err)
}
```

- Use `%w` to wrap errors (preserves unwrapping with `errors.Is`/`errors.As`)
- Error messages: lowercase, no punctuation at end
- Custom error types for domain errors: `type NotFoundError struct { ID string }`

## Error checking — All of them

Go's `errcheck` linter (or `staticcheck`) catches ignored errors. 
Every `_, err := ...` pattern must check err. 
**Including `defer file.Close()` — use:**

```go
defer func() {
    if cerr := file.Close(); cerr != nil && err == nil {
        err = cerr
    }
}()
```

## Goroutines — Always have an exit path

```go
// ❌ Goroutine leak — no way to stop it
go func() {
    for {
        process()
    }
}()

// ✅ Context cancellation
go func() {
    for {
        select {
        case <-ctx.Done():
            return
        default:
            process()
        }
    }
}()
```

- Every goroutine must have a way to exit (`ctx.Done()`, channel, or bounded loop)
- Use `sync.WaitGroup` to wait for goroutines before shutdown
- Race detector in tests: `go test -race ./...`

## Interfaces — Small, specific

```go
// ❌ God interface
type UserService interface {
    Create(u User) error
    Get(id string) (User, error)
    Update(u User) error
    Delete(id string) error
    List() ([]User, error)
    Authenticate(email, password string) (Token, error)
    // 10 more methods...
}

// ✅ Small, composable interfaces
type UserGetter interface {
    Get(id string) (User, error)
}
type UserCreator interface {
    Create(u User) error
}
```

- Accept interfaces, return structs
- Interface should be defined where it's used, not where it's implemented

## Context — Thread through everything

```go
// ❌ No context
func GetUser(id string) (User, error) {
    return db.QueryRow("SELECT * FROM users WHERE id = $1", id)
}

// ✅ Context first parameter, always
func GetUser(ctx context.Context, id string) (User, error) {
    return db.QueryRowContext(ctx, "SELECT * FROM users WHERE id = $1", id)
}
```

- `context.Context` is always the FIRST parameter
- Never store context in structs — pass it through functions
- Use `ctx.Done()` to cancel long operations

## Naming

```go
// ❌ Java-style
getUserById()
HTTPSServerPort
myVariableName

// ✅ Go-style
getUser()       // short, idiomatic
httpsServerPort // acronyms: all caps only if whole word
myVarName       // camelCase
```

- Exported = PascalCase, unexported = camelCase
- Acronyms: `URL`, `HTTP`, `ID` (all-caps) not `Url`, `Http`, `Id`
- Short names OK in short scopes: `i`, `v`, `err`, `ok`

## Testing

```go
// Table-driven tests — Go standard
func TestGetUser(t *testing.T) {
    tests := []struct{
        name    string
        id      string
        want    User
        wantErr bool
    }{
        {"valid id", "123", User{ID: "123"}, false},
        {"empty id", "", User{}, true},
    }
    
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got, err := GetUser(context.Background(), tt.id)
            if (err != nil) != tt.wantErr {
                t.Errorf("GetUser() error = %v, wantErr %v", err, tt.wantErr)
            }
            // ...
        })
    }
}
```

## Gate checks (gate.sh already handles these)

```bash
go build ./...    # must compile
go vet ./...      # catches common mistakes
go test -race ./... # race condition detection
staticcheck ./... # extended static analysis (if installed)
```
