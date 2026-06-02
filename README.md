# Pixie Tester

Test harness for [Pixie](https://github.com/anomalyco/self_healing_gh_actions) — the AI auto-fix pipeline for GitHub Actions.

Contains intentional bugs that Pixie detects and fixes. Run through the workflow below to verify Pixie creates PRs that resolve each issue.

---

## Bugs

### Bug 1: Order#apply_discount nil error

`app/models/order.rb:7` calls `discount_code.percentage` without checking if `discount_code` is nil. Orders without a discount code raise NoMethodError.

**Trigger:** Create an Order without a discount_code, then call `apply_discount`:

```ruby
order = Order.create!(total: 100, status: "pending")
order.apply_discount  # => NoMethodError: undefined method `percentage' for nil
```

### Bug 2: Product#price_with_tax_buggy wrong formula

`app/models/product.rb:18` returns `price * TAX_RATE` (the tax amount only) instead of `price * (1 + TAX_RATE)` (price including tax).

**Trigger:** Call `price_with_tax_buggy` on any product:

```ruby
product = Product.create!(name: "Widget", price: 100, sku: "WGT-001")
product.price_with_tax_buggy  # => 8.0 (expects 108.0)
```

### Bug 3: CheckoutService charges before inventory check

`app/services/checkout_service.rb:10` calls `charge_payment` before checking whether sufficient inventory exists. If stock runs out between the check and the decrement, the customer is charged but the order cannot be fulfilled.

**Trigger:** Create an order with quantity exceeding available stock:

```ruby
product = Product.create!(name: "Widget", price: 50, sku: "WGT-002")
InventoryItem.create!(product: product, quantity: 1)
order = Order.create!(total: 0, status: "pending")
CheckoutService.new(order: order, product: product, quantity: 5).call
# Customer is charged $250 even though only 1 item in stock
```

### Bug 4: OrdersController strong params crash

`app/controllers/orders_controller.rb:5` passes `params[:order]` directly to `order_params` without handling nil. Requests without an `order` key raise ActionController::ParameterMissing.

**Trigger:** POST to `/orders` without the `order` param:

```bash
curl -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"product_id": 1, "quantity": 2}'
# => ActionController::ParameterMissing
```

---

## Setup

```bash
bundle install
bin/rails db:create db:migrate
```

## Run Tests

Tests confirm the bugs exist. They fail until Pixie fixes the code:

```bash
bundle exec rspec spec/models/order_spec.rb \
                spec/models/product_spec.rb \
                spec/services/checkout_service_spec.rb \
                spec/requests/orders_spec.rb
```

Expected: 9 examples, 4 failures.

## Pixie Workflow

1. Pixie's New Relic integration creates a GitHub issue from each error.
2. Pixie labels the issue `ai-fix`, triggering the fix orchestrator.
3. The AI analyzes the failing code and spec, generates a fix, and opens a PR.
4. Validation workflow runs the targeted specs.
5. Human reviews and merges.

---

## Structure

```
├── .github/
│   ├── workflows/         # Pixie workflows (copied from Pixie repo)
│   └── scripts/           # Pixie Python scripts
├── app/
│   ├── controllers/orders_controller.rb   # Bug 4
│   ├── models/order.rb                    # Bug 1
│   ├── models/product.rb                  # Bug 2
│   └── services/
│       ├── checkout_service.rb            # Bug 3
│       └── payment_gateway.rb
├── spec/
│   ├── models/order_spec.rb
│   ├── models/product_spec.rb
│   ├── requests/orders_spec.rb
│   └── services/checkout_service_spec.rb
└── README.md
```
