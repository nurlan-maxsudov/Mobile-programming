# Lab 11 notes

## Part 1: Setup and first request

**Question: In product.json, find one field that is a number, one that is a list of strings, one that is a nested object and one that is a list of objects.**

The `price` field is a number: its value is `9.99`. The `tags` field is a list of strings containing `"beauty"` and `"mascara"`. For a nested object, there is `dimensions`, which contains the product's width, height, and depth. The `reviews` field is a list of objects, since each review has its own rating, comment, date, and reviewer details.

**Question: Change the address to /products/0. What status code and body come back?**

The request returned status code `404` with this body:

```json
{"message":"Product with id '0' not found"}
```

This means there is no product with ID `0`.

## Part 2: Models from JSON

**Question: What exactly happens if you write `json['price'] as double` and the server sends `10`? Is the error found at compile time or at run time?**

JSON decoding turns `10` into an `int`. Using `as double` does not convert it, so the cast fails at runtime with a type error. The compiler cannot catch this because the value coming from the map is dynamic. Using `(json['price'] as num).toDouble()` works for both `10` and `9.99`.

**Question: Why is it better to test `fromJson` with a saved file than with a live request?**

A saved file gives the test the same input every time, and it works without an internet connection. If the test fails, we can focus on the parsing code instead of wondering whether the server is down or its data has changed.

**Question: What happens when `brand` and `tags` are missing?**

A missing `brand` becomes `null`, since not every product has a brand. I chose to make missing `tags` an empty list. That way, the product still loads and there are simply no tags to display.

## Part 4: A Cubit for the list

**Question: Add `?delay=3000` to the list request. Leave the screen during the wait: what would happen without the `isClosed` check?**

If leaving the screen disposes its `BlocProvider`, the Cubit is closed while the request is still waiting. When the response arrives, calling `emit` on that closed Cubit throws a `StateError`. The `isClosed` check lets us stop without trying to update a screen that has already been disposed. Just opening the details screen keeps the list route alive, so that alone does not close the list Cubit.

The delayed navigation experiment has not been run on a device yet.

**Question: Why does the test use `isA<…>()` instead of `ProductsLoaded([...])`? What would you add to the state class to compare by value?**

The test is checking the order of state types: loading first, then loaded or error. Two separately created `ProductsLoaded` objects are not equal by default, even if they contain the same data. To compare them by value, I would implement `==` and `hashCode`, or use `Equatable` and list the fields to compare. The product objects inside the list would also need value equality.

## Part 5: A Bloc for search

**Question: Temporarily add `delay: 3000` to the search query, search for `phone` and immediately for `laptop`. Only laptop results may appear. What did you observe?**

The live three-second-delay experiment has not been run on a device yet. In the offline test, the phone response was held back while the laptop search finished. After the phone response was released, the state still contained Laptop and no Phone results had been emitted. A separate test also passed for clearing a pending search: the state stayed idle when the old response arrived. These tests check the cancellation behavior, but the live demonstration is still pending.

## Final checkpoint questions

**Question 1: Trace one product from the HTTP response to a row on screen: name every type it passes through (`String`, `Map`, `Product`, state) and the file where each step happens.**

In `lib/data/product_api.dart`, the HTTP client returns an `http.Response`. Its body is a `String`, which `_get` decodes into a `Map<String, dynamic>`. `ProductPage.fromJson` in `lib/models/product_page.dart` reads the products list and passes each product map to `Product.fromJson` in `lib/models/product.dart`. That creates a typed `Product`, including its `Dimensions` and the `Review` objects parsed in `lib/models/review.dart`.

The API returns a `ProductPage` containing a `List<Product>`. In `lib/cubit/products_cubit.dart`, the Cubit puts that list into `ProductsLoaded`, defined in `lib/cubit/products_state.dart`. The `BlocBuilder` in `lib/screens/products_screen.dart` receives the state and passes each product to `ProductTile` in `lib/widgets/product_tile.dart`, which displays the thumbnail, title, price, and rating.

**Question 2: Which errors can `getProducts` meet, and which state does the user see for each?**

The server can return an unsuccessful status such as 404 or 500, the request can take longer than ten seconds, the connection can fail, or the response can contain invalid JSON. The API turns each of these into an `ApiException` with a readable message. During the first load or a refresh, the Cubit turns that exception into `ProductsError`, so the screen shows the message and a Retry button.

If loading the next page fails, the Cubit keeps `ProductsLoaded` and adds a `loadMoreError` message. This lets the user retry without losing the products already on screen. The models assume the required fields have the expected types; valid JSON with an unexpected model structure could still cause a parsing error outside those handled cases.

**Question 3: When would you choose a Cubit and when a Bloc? Use your list and your search as the examples.**

I would use a Cubit when the screen has straightforward actions that can be called as methods. The product list is a good example: it calls `load()` or `loadMore()`, and the Cubit updates the state.

I would use a Bloc when the order and handling of events matter. Search can receive another query before the first request finishes. With `SearchSubmitted` events and `restartable()`, the Bloc can stop an older search from changing the results after a newer search starts.

**Question 4: What does `restartable()` do, and what would the user see with the default transformer instead?**

When a new event arrives, `restartable()` cancels the previous handler and processes the new one. The old HTTP request may still finish, but its handler can no longer emit results. Here, clear and submit use the same handler, so clearing also cancels an active search.

The default transformer processes events concurrently. If a phone search finishes after a newer laptop search, its results could replace the laptop results even though the user has already moved on to a different query.

**Question 5: Why must widgets never call `http.get` or read a `Map` directly? Give two reasons.**

First, keeping requests and parsing out of widgets makes the code easier to change. The API service handles server details and errors, while the widgets only decide how to display a state. It also avoids accidentally starting requests whenever a widget rebuilds.

Second, it makes testing easier. We can test the API with a mock client and test the state changes without opening a screen or using the internet. Widgets get typed products, so they do not have to guess JSON keys or cast values while building the UI.

## Stretch goals

### 1. Categories

`CategoriesCubit` loads `/products/category-list` and owns the selected chip. Selecting a chip makes `ProductsCubit` load `/products/category/{slug}`; All restores `/products`. Refresh and pagination preserve the selected category. A request counter prevents responses for an earlier category from replacing the current selection.

### 2. Offline copy

`PreferencesProductCache` stores a successful product page as JSON using `SharedPreferencesAsync`. Hand-written `toJson` methods serialize Product, Dimensions and ProductPage, and Review uses generated serialization. Each category has its own cache key. Loading more updates the saved snapshot to include the products already shown. If a request fails, the matching saved page is displayed with an Offline copy banner and a Retry button; pagination is disabled until a live load succeeds. Corrupt or unavailable storage falls back to the normal error view. This caches product data, not image files or separate detail requests.

### 3. Add a product

The Add product form validates the title, non-negative finite price and description. `AddProductCubit` calls `ProductApi.addProduct`, which sends a JSON POST to `/products/add`. The success screen shows the returned ID, title, price and description. DummyJSON simulates creation and does not persist it, so this new product never appears in the catalog. The form and success screen explain this behavior. A failed submission can be retried, and duplicate taps during submission are ignored.

Reference: https://dummyjson.com/docs/products#products-add

### 4. Code generation comparison

The original hand-written Review parser is preserved in the `p2-models` through `p5-bloc` Git checkpoints. For this stretch goal only, Review now uses `@JsonSerializable`, a `part 'review.g.dart'` directive, and generated `_$ReviewFromJson` / `_$ReviewToJson` helpers. Regenerate with `dart run build_runner build`.

Both versions map rating, comment and reviewerName, and parse date using `DateTime.parse`. Generated serialization also converts the date back using `toIso8601String`. The generator uses `(json['rating'] as num).toInt()` whereas the original parser used `as int`. Generation reduces repetitive mapping work but adds annotations, build dependencies and a regeneration step whenever the model changes. Product, Dimensions and ProductPage remain hand-written.

### Verification status

The user reports that the main app flows worked in their emulator before these stretch additions. The stretch features still need a fresh device demonstration. Automated tests cover category selection/pagination and stale responses, JSON cache recovery and corruption, simulated POST success/error/retry, duplicate-submit prevention, and generated review parsing. No live delayed-search experiment or recording is claimed here.

Validation after implementation: `flutter analyze` reports no issues, all 20
`flutter test` tests pass, and `flutter build apk --debug` succeeds. The new native
storage plugin requires stopping and rerunning the app rather than hot reload.
