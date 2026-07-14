# PHP & Laravel Patterns
## Load when: working on PHP projects, Laravel apps, WordPress

---

## Laravel Architecture

```
app/
  Http/
    Controllers/    ← thin, delegate to services
    Requests/       ← validation here, not controllers
    Resources/      ← API response transformation
  Models/           ← Eloquent models + relationships
  Services/         ← business logic lives here
  Repositories/     ← DB queries (optional, for complex apps)
  Jobs/             ← queued background work
  Events/ + Listeners/  ← event-driven patterns
  Policies/         ← authorization rules
```

## Controller Rules

```php
// Controllers = thin orchestrators only
class OrderController extends Controller
{
    public function __construct(private OrderService $orders) {}

    public function store(StoreOrderRequest $request): JsonResponse
    {
        // 1. Validate (done by Request class)
        // 2. Authorize
        $this->authorize('create', Order::class);
        // 3. Delegate
        $order = $this->orders->create($request->validated());
        // 4. Respond
        return new OrderResource($order);
    }
}

// ❌ Never: business logic, DB queries, complex conditionals in controllers
```

## Form Request Validation

```php
class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create-orders');
    }

    public function rules(): array
    {
        return [
            'product_id' => ['required', 'exists:products,id'],
            'quantity'   => ['required', 'integer', 'min:1', 'max:100'],
            'address'    => ['required', 'string', 'max:500'],
        ];
    }
}
```

## Eloquent Best Practices

```php
// Eager loading — always, never lazy load in loops
$orders = Order::with(['user', 'items.product'])->where('status', 'pending')->get();

// Scopes for reusable query logic
class Order extends Model {
    public function scopePending($query) { return $query->where('status', 'pending'); }
    public function scopeForUser($query, $userId) { return $query->where('user_id', $userId); }
}
Order::pending()->forUser($userId)->get();

// Never select * in production
User::select(['id', 'name', 'email'])->get();

// Chunk for large datasets
User::chunk(200, function ($users) {
    foreach ($users as $user) { /* process */ }
});

// Use DB transactions
DB::transaction(function () use ($order, $payment) {
    $order->update(['status' => 'paid']);
    $payment->save();
});
```

## Queue Jobs

```php
class ProcessPayment implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;
    public int $backoff = 60; // seconds between retries

    public function __construct(private Order $order) {}

    public function handle(PaymentGateway $gateway): void
    {
        // Make idempotent — check if already processed
        if ($this->order->payment_processed) return;
        
        $gateway->charge($this->order);
        $this->order->update(['payment_processed' => true]);
    }

    public function failed(\Throwable $e): void
    {
        // Notify, log, cleanup
        Log::error('Payment failed', ['order' => $this->order->id, 'error' => $e->getMessage()]);
    }
}

// Dispatch
ProcessPayment::dispatch($order)->delay(now()->addMinutes(5));
```

## Security Checklist

```php
// CSRF: @csrf in all POST forms (automatic with Blade)
// Mass assignment: always define $fillable or $guarded
protected $fillable = ['name', 'email']; // whitelist
// Never: protected $guarded = []; in production

// SQL injection: always use Eloquent or parameterized queries
// ❌ DB::select("SELECT * FROM users WHERE id = $id");
// ✅ DB::select("SELECT * FROM users WHERE id = ?", [$id]);

// Authorization: always check policies
$this->authorize('update', $post); // in controller
// Or: Gate::authorize('update-post', $post);

// Sensitive env vars: never in code, always in .env
// Validate required env vars in AppServiceProvider::boot()
```

## PHP 8 Patterns

```php
// Named arguments
User::create(name: 'John', email: 'john@example.com');

// Nullsafe operator
$city = $user?->address?->city;

// Match expression (better switch)
$label = match($status) {
    'active' => 'Active',
    'pending' => 'Pending',
    default => 'Unknown'
};

// Constructor property promotion
class UserService {
    public function __construct(
        private readonly UserRepository $repo,
        private readonly Mailer $mailer,
    ) {}
}

// Readonly properties
class Money {
    public function __construct(
        public readonly int $amount,
        public readonly string $currency,
    ) {}
}
```

## Performance

```php
// Cache expensive queries
$users = Cache::remember('active-users', 3600, fn() => User::active()->get());

// Eager load relationships in API resources
class UserResource extends JsonResource {
    public function toArray($request): array {
        return [
            'id' => $this->id,
            'orders' => OrderResource::collection($this->whenLoaded('orders')),
            // whenLoaded prevents N+1 — only includes if already eager loaded
        ];
    }
}

// Use pagination
return User::paginate(20); // NOT ->get() for large tables
```
