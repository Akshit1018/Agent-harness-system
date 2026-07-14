# PHP Patterns — Always Active Rules
## Applied when: PHP files detected in project

---

## Code Quality

- Always use strict types: `declare(strict_types=1);` at top of every file
- Type hints on ALL function parameters and return types
- Never use `@` error suppression operator
- Never use `extract()`, `compact()`, `eval()`, `goto`
- Use `match` over `switch` for value mapping
- Use named arguments for clarity on functions with 3+ params
- Constructor property promotion for simple value objects
- `readonly` properties for immutable data

## Security

- Never use `$_GET`/`$_POST` directly — always validate/sanitize first
- Parameterized queries always — never string-concatenated SQL
- `htmlspecialchars()` or template escaping before any HTML output
- `password_hash(PASSWORD_BCRYPT, ['cost' => 12])` — never MD5/SHA1
- `session_regenerate_id(true)` after login
- Validate file uploads: MIME type check + store outside webroot

## Error Handling

```php
// Throw specific exceptions — never swallow errors
try {
    $result = $this->service->process($data);
} catch (NotFoundException $e) {
    throw new HttpException(404, $e->getMessage(), $e);
} catch (\Exception $e) {
    Log::error('Unexpected error', ['context' => $data, 'error' => $e]);
    throw new HttpException(500, 'Internal server error', $e);
}

// Use exception chaining — always pass $previous
throw new ServiceException('Payment failed', 0, $originalException);
```

## Testing

- PHPUnit for unit/integration tests
- Test file: `tests/Unit/ServiceTest.php` mirrors `app/Services/Service.php`
- Data providers for multiple input scenarios
- Mock external dependencies: `$this->createMock(ExternalService::class)`
- Minimum 80% coverage for service layer

## Autoloading

- PSR-4 autoloading always
- One class per file
- Class name matches filename exactly
- Namespace matches directory structure
