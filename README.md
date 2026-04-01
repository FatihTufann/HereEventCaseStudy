# HereEvent iOS Case Study (Q1) - Digital Wallet Dashboard

This repository contains my implementation of **Q1: Digital Wallet Dashboard** from the iOS case study brief.

This README is intentionally written as both:
- build/run documentation
- and the brief architectural/trade-off document requested in deliverables

## Scope

This submission focuses on the requested Q1 scope:
- single Wallet Dashboard screen in SwiftUI
- mock data driven flow
- clean architecture decisions that allow replacing mock with a real service later

## Q1 Requirement Mapping

### 1) Core UI Elements

Implemented:
- wallet balance card with **Top Up** action
- horizontal linked children list (name, avatar placeholder, child balance)
- vertical recent transactions list (description, amount, date, income/expense icon)
- bottom tab bar with 3 tabs (**Wallet**, **Activity**, **Profile**), only Wallet functional

### 2) Architecture

Implemented:
- architecture pattern: **MVVM**
- ViewModel depends on a protocol (`DashboardServiceProtocol`)
- mock and live services are swappable without changing View or ViewModel contracts
- reactive binding: `@Published` state through a generic `BaseViewModel<ViewState<T>>`
- navigation uses a lightweight Router layer (`MVVM + Router`) so ViewModel emits route intents instead of owning navigation logic

### 3) UI States

Implemented:
- **Loaded** state
- **Empty** state (icon + message for new wallet/no transactions)
- **Error** state (user-friendly message + Retry button)
- native pull-to-refresh support on dashboard content via SwiftUI `.refreshable`

Additionally:
- loading skeleton/shimmer state exists for improved UX

### 4) Visual Direction

Implemented:
- clean fintech-oriented UI tokens (colors, spacing, typography)
- dynamic color system for **Light/Dark Mode**
- polished layout for iPhone 15 Pro width class

Not added intentionally:
- in-app manual theme switch (not requested by case)

## Deliverables Mapping (from brief)

1. Public GitHub repository  
This repository is prepared for submission.

2. Project compiles on latest stable Xcode (iOS 17+)  
Target and implementation are compatible with iOS 17+.

3. Brief written architecture/trade-off notes  
Included directly in this README under:
- Architecture
- Technical Decisions and Trade-offs
- Security Considerations
- What I Would Improve Next

4. Q1 technical deliverables  
- SwiftUI views for all required states
- ViewModel with mock provider behind protocol
- Wallet/Child/Transaction models
- documented state-management rationale

## Project Structure

```text
HereEventCaseStudy/
  App/
    HereEventCaseStudyApp.swift
    AppDependencies.swift
  Core/
    Base/
    Configuration/
    Constants/
    Networking/
    Theme/
    UI/
    Utils/
  Features/
    Dashboard/
      Builder/
      Data/
      Models/
      Navigation/
      View/
      ViewModel/
    MainTab/
      Builder/
      View/
  Resources/
    Mocks/
      wallet_loaded.json
      wallet_empty.json
```

## Build and Run

### Xcode

1. Open `HereEventCaseStudy.xcodeproj`
2. Select `HereEventCaseStudy` scheme
3. Run on iPhone Simulator (iPhone 15 Pro recommended)

### Command Line

```bash
xcodebuild -project HereEventCaseStudy.xcodeproj -scheme HereEventCaseStudy -destination 'platform=iOS Simulator,name=iPhone 15 Pro' build
```

## Tests

Run all tests:

```bash
xcodebuild -project HereEventCaseStudy.xcodeproj -scheme HereEventCaseStudy -destination 'platform=iOS Simulator,name=iPhone 15 Pro' test
```

Current automated coverage includes:
- `WalletDashboardViewModelTests`
  - loaded / empty / error state transitions
  - `loadIfNeeded` idempotency (does not refetch after first success)
  - retry behavior after initial failure
- `DashboardServiceTests`
  - correct endpoint usage (`/wallet/dashboard`)
  - response normalization (transaction sort order)

ViewModel tests primarily focus on state transitions to ensure UI reliability independent of the data source.

## Mock Data

Mock payloads:
- `HereEventCaseStudy/Resources/Mocks/wallet_loaded.json`
- `HereEventCaseStudy/Resources/Mocks/wallet_empty.json`

State simulation:
- app runtime uses loaded mock scenario
- previews include loaded/empty/error variants

## Architecture Summary

### Why MVVM

MVVM fits SwiftUI state rendering and keeps business/UI state transitions out of View files.
This separation improves testability and keeps business logic independent from view rendering.

### Why SwiftUI

SwiftUI was preferred for its declarative nature and strong integration with state-driven architectures like MVVM.

### Data Layer Decoupling

- `WalletDashboardViewModel` depends on `DashboardServiceProtocol`
- `DashboardMockService` serves mock JSON for current case flow
- `DashboardService` (live path) uses `NetworkManager` + `Endpoint`
- API payloads are decoded into DTOs (`WalletDashboardResponseDTO`) and then mapped to domain models via `WalletDashboardMapper`
- this keeps View/ViewModel contracts independent from backend field-level changes
- both mock and live flows use the same `DTO -> Domain -> normalized()` pipeline for consistent behavior

### Builder / Composition

`WalletDashboardBuilder` and `MainTabBuilder` act as composition points where View, ViewModel, and service dependencies are wired together.
This keeps dependency construction out of view files and provides a single place to switch between mock/live wiring.
`WalletDashboardViewModel` is created in the builder layer, owned by `MainTabView` via `@StateObject`, and observed by `WalletDashboardView` via `@ObservedObject` for clear lifecycle ownership.
The same builder layer also wires `WalletDashboardRouter` and injects route callbacks into the ViewModel, keeping navigation orchestration outside business logic.

This implementation follows a practical POP + DI approach:
- POP: protocol-based boundaries (`DashboardServiceProtocol`, `NetworkProtocol`) define behavior contracts.
- DI: concrete implementations are injected via builders, which keeps code testable and allows mock/live swapping without changing ViewModel logic.

### Switching from Mock to Live API

Current runtime wiring uses `DashboardMockService` in `WalletDashboardBuilder.makeModule`.
To switch to live API, replace that service assignment with `DashboardService(networkManager: dependencies.networkManager)` in:
- `HereEventCaseStudy/Features/Dashboard/Builder/WalletDashboardBuilder.swift`

No View or ViewModel contract changes are required because both implementations conform to `DashboardServiceProtocol`.

### Navigation

Navigation is organized with `NavigationStack(path:)` + `WalletDashboardRouter`.
`WalletDashboardViewModel` emits route intents (`topUp`, `transactions`, `childDetails`, `transactionDetails`) and the router updates the path.
Within Q1 scope, these routes currently open placeholder destination screens to demonstrate scalable wiring.

### Networking Layer

Networking is designed with a lightweight `Endpoint` abstraction so request definitions remain type-safe and easily extendable.
Errors are mapped into typed `NetworkError` values to keep failure handling consistent across layers.
Request-level timeout configuration is supported via `Endpoint.timeoutInterval`.
For resilience, `NetworkManager` includes controlled retry with exponential backoff for transient failures on idempotent `GET` requests only.
In-flight requests are cancellation-aware, and screen-level disappearance triggers cancellation to avoid unnecessary work.

### State Management

`BaseViewModel<Value>` + `ViewState<Value>`:
- `idle`
- `loading`
- `success(Value)`
- `failure(Error)`

Dashboard-specific state (`loaded/empty/error`) is derived in `WalletDashboardViewModel`.
This abstraction is intentionally lightweight and reusable across features without introducing unnecessary complexity.

### Design Principles

- ViewModels are focused on state transformation, avoiding direct UI rendering and networking responsibilities.
- The modular structure allows adding new features without impacting existing modules.
- The codebase follows clean code practices and practical SOLID alignment through clear responsibility boundaries, protocol-first abstractions, and dependency injection.

## Future Scalability

The current structure is intentionally feature-oriented and kept as a single app target for simplicity and faster iteration, which is appropriate for this case scope.

Responsibilities are clearly separated (View, ViewModel, Service, Models, Core utilities), allowing the project to evolve into a modular architecture without changing existing View-ViewModel contracts.

Potential modularization path (SPM-based):
- extract shared layers into local Swift packages (for example `CoreDesignSystem`, `CoreUI`, `CoreNetwork`)
- keep feature modules isolated while exposing protocol-first boundaries for low coupling
- enable clearer ownership and parallel team development without cross-module merge pressure

## Technical Decisions and Trade-offs

1. Linked Children section intentionally has no "See All"  
Reason: dataset is small and naturally bounded for this screen.

2. Transactions "See All" flow is placeholder for future list screen  
Future screen can be designed with pagination if backend supports paged responses.

3. Transactions are sorted in-app as a defensive measure  
Even if backend currently returns ordered data, relying blindly on that is risky.  
Current `recent_transactions` payload size is small, so local sorting has negligible impact.

4. Pagination/performance note  
For a future "all transactions" screen with large volume, pagination should be backend-driven.  
For financial transaction lists, cursor-based pagination would generally be preferred over offset-based pagination to reduce missing/duplicated items during concurrent updates.

5. Children list avoids lazy container intentionally  
Data volume is small; a regular container keeps implementation simpler and avoids premature complexity.

6. Avatar placeholder decision  
Case requested placeholder avatars; initials-based placeholders are used.  
If remote image URLs were required, image caching/loading libraries (for example Kingfisher-like approach) would be added.

7. Navigation routes are implemented as placeholder destinations  
Top Up, See All transactions, child item tap, and transaction row tap are wired through router/path. Final feature screens are intentionally deferred to keep scope focused on Q1.

8. Localization is not implemented in this scope  
`Localizable.strings` based localization can be added later without architectural changes.

9. Light/Dark mode support  
Dynamic color tokens are implemented; in-app manual theme switching was intentionally not included in current scope.

## Environment, Base URL, and Schemes

Current case setup:
- base URL is centralized in `Core/Configuration/AppEnvironment.swift`

Production-grade expectation:
- multiple schemes/configurations (for example `Debug`, `Staging`, `Production`)
- environment values injected via `xcconfig` and build settings
- base URL should come from config rather than hardcoded constants

This case keeps environment setup minimal while preserving a clean migration path.

## Security Considerations (Q1 Context)

Implemented now:
- clear networking boundaries (endpoint protocol + centralized network manager)
- controlled error propagation via typed `NetworkError`
- safer logging approach with privacy-aware defaults
- request-level timeout support
- controlled retry strategy for transient `GET` failures (`timedOut`, `notConnectedToInternet`, `networkConnectionLost`)
- cancellation-aware request flow to prevent stale/off-screen updates

Recommended next steps (production hardening):
- SSL pinning / certificate pinning
- auth token management and secure storage strategy
- request interceptor/adapter layer for authorization concerns (Bearer injection, token refresh, and controlled 401 retry flow)
- request/response sanitization and stricter logging policies
- advanced resilience patterns (for example jittered backoff tuning, circuit breaking, reachability-aware retry policies)

For a wallet application, protecting transaction data integrity and reducing MITM risk is critical; therefore SSL pinning would be a high-priority production hardening item.

## Future API Considerations

- pagination strategy alignment with backend contract
- caching strategy for dashboard and transaction summaries
- offline-first stale-while-revalidate strategy (show last known data from local cache, then refresh in background)
- offline/error-tolerant behavior for better user experience

## Tooling Notes

- SwiftLint is integrated through SPM Build Tool Plugin.
- FLEX can be added later in debug builds for runtime inspection and faster QA workflows.
- With proper scheme/environment setup, debug builds can be pointed to test/staging APIs while production stays isolated.
- A CI pipeline (for example GitHub Actions or Bitrise) can enforce build, tests, and lint checks on every PR to keep the main branch consistently releasable.

## What I Would Improve Next

1. Add full transactions screen behind "See All" with backend-driven pagination.
2. Complete Top Up flow/navigation.
3. Add localization infrastructure.
4. Strengthen production network hardening (pinning, token lifecycle, advanced resilience/observability).
5. Expand automated tests (unit + UI + snapshot for Light/Dark).
6. Add local cache storage (SwiftData or file-based) to support offline-first dashboard experience.
7. Add CI/CD pipeline gates (build + test + SwiftLint on pull requests) before merge.
