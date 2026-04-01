# Q2 - Security-Aware Code Review

## 1) Manual Review (Without AI)

Below is my manual review of the provided `AuthManager` snippet before using any AI assistance.

### 1. Insecure Storage of Sensitive Data (Critical)
**Location:** `saveUserCredentials(token:pin:)`

```swift
UserDefaults.standard.set(token, forKey: "auth_token")
UserDefaults.standard.set(pin, forKey: "wallet_pin")
```

**Problem:** Sensitive user data (authentication token and wallet PIN) is stored in `UserDefaults`. `UserDefaults` is not designed for secure storage and keeps values in plaintext.  
**Why it is a problem:**
- `UserDefaults` data can be dumped relatively easily.
- It may be accessible through jailbreak, backup extraction, or debugging tools.
- There is no encryption or Secure Enclave-level protection.
**Fintech impact:** In device compromise or data leak scenarios, this can lead to unauthorized account access and wallet misuse.

### 2. PIN Stored as Plaintext (Critical)
**Location:** `saveUserCredentials(token:pin:)`, `loadCredentials()`

**Problem:** The wallet PIN is stored directly without hashing/encryption.  
**Why it is a problem:**
- PIN can be read directly.
- It is extractable from memory or disk.
**Fintech impact:** The most sensitive transaction-verification secret can be compromised directly; this is a severe security violation and may conflict with compliance expectations.

### 3. Logout Does Not Clear Persisted Data (Critical)
**Location:** `logout()`

```swift
func logout() {
    currentToken = nil
    walletPin = nil
}
```

**Problem:** Logout only clears in-memory values; persisted values in `UserDefaults` are not removed.  
**Why it is a problem:**
- On next app launch, `loadCredentials()` can restore credentials.
- User thinks they are logged out while session material still exists.
**Fintech impact:** On shared devices, another user may regain access to the previous user’s account.

### 4. Sensitive Data Kept in Memory Unnecessarily (High)
**Location:** class properties

```swift
var currentToken: String?
var walletPin: String?
```

**Problem:** Sensitive values are kept in singleton memory for an unbounded duration.  
**Why it is a problem:**
- Accessible via memory dump attacks.
- Data lifecycle is not controlled.
**Fintech impact:** Keeping token/PIN in memory longer than necessary increases compromise risk, especially with backgrounded app states.

### 5. Credentials Loaded Without Biometric Enforcement (Critical)
**Location:** `loadCredentials()`

```swift
func loadCredentials() -> Bool {
    if let token = UserDefaults.standard.string(forKey: "auth_token"),
       let pin = UserDefaults.standard.string(forKey: "wallet_pin") {
```

**Problem:** Stored credentials are loaded directly without requiring biometrics first.  
**Why it is a problem:**
- Biometric authentication is not mandatory.
- Secure access flow is not enforced.
**Fintech impact:** Anyone holding the device can potentially restore credentials and access wallet data.

### 6. Incorrect Biometric Policy for “Biometric Only” Requirement (Critical)
**Location:** `authenticateWithBiometrics(completion:)`

```swift
context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
```

**Problem:** `.deviceOwnerAuthentication` allows passcode fallback and does not enforce biometrics only.  
**Why it is a problem:**
- Face ID / Touch ID is not strictly required.
- Security assurance is weakened.
**Fintech impact:** If product/security requirement is biometric-only access, this is a direct requirement breach.

### 7. Biometric Authentication Not Bound to Secure Data Access (Critical)
**Location:** `authenticateWithBiometrics(completion:)`

**Problem:** Biometric result is not tied to secure credential retrieval/storage policy.  
**Why it is a problem:**
- Authentication returns only a boolean.
- There is no Keychain access-control coupling.
**Fintech impact:** Biometric step becomes cosmetic instead of enforcing real protection at storage-access level.

### 8. Deprecated / Unnecessary API Usage (Low)
**Location:** `saveUserCredentials(token:pin:)`

```swift
UserDefaults.standard.synchronize()
```

**Problem:** `synchronize()` is legacy/deprecated behavior and not recommended in modern iOS code.  
**Why it is a problem:**
- Unnecessary performance overhead.
- Not aligned with current platform guidance.
**Fintech impact:** Not a direct security breach, but weakens production-grade quality.

### 9. Lack of Structured Error Handling (High)
**Location:** multiple methods

**Problem:**
- Biometric flow does not return detailed error types.
- Storage operation failures are not surfaced with typed errors.
- `loadCredentials()` returns only `Bool`, losing error context.
**Why it is a problem:**
- Failures are hard to observe and debug.
- User feedback cannot be accurate.
**Fintech impact:** Authentication failure paths are handled poorly, reducing both security reliability and user trust.

### 10. Unnecessary UIKit Import (Low)
**Location:** file imports

```swift
import UIKit
```

**Problem:** `UIKit` is not used in this class.  
**Why it is a problem:**
- Unnecessary dependency.
- Reduces code cleanliness.
**Fintech impact:** No direct security effect, but it is a code-quality smell in a security-sensitive component.

### 11. Thread-Safety Risk in Global Mutable State (High)
**Location:** singleton usage

```swift
static let shared = AuthManager()
```

**Problem:** Shared mutable state (`currentToken`, `walletPin`) is not thread-safe.  
**Why it is a problem:**
- Concurrent access can create data races/inconsistent state.
**Fintech impact:** Inconsistent auth state can cause incorrect authorization behavior during critical wallet operations.

## 2) AI-Assisted Review

### 2.1 Exact Prompt Used

```text
input promt

import Foundation import UIKit class AuthManager { static let shared = AuthManager() var currentToken: String? var walletPin: String? func saveUserCredentials(token: String, pin: String) { UserDefaults.standard.set(token, forKey: "auth_token") UserDefaults.standard.set(pin, forKey: "wallet_pin") UserDefaults.standard.synchronize() self.currentToken = token self.walletPin = pin } func loadCredentials() -> Bool { if let token = UserDefaults.standard.string(forKey: "auth_token"), let pin = UserDefaults.standard.string(forKey: "wallet_pin") { self.currentToken = token self.walletPin = pin return true } return false } func authenticateWithBiometrics(completion: @escaping (Bool) -> Void) { let context = LAContext() var error: NSError? &error) { if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: context.evaluatePolicy(.deviceOwnerAuthentication, success, _ in localizedReason: "Login to your wallet") { completion(success) } } else { completion(false) } } func logout() { currentToken = nil walletPin = nil } } I reviewed this code and the problematic parts I identified are below. . Manual Code Review (Without AI) 1. Insecure Storage of Sensitive Data (Critical) Location: saveUserCredentials(token:pin:) UserDefaults.standard.set(token, forKey: "auth_token") UserDefaults.standard.set(pin, forKey: "wallet_pin") Problem: Sensitive user data (authentication token and wallet PIN) is stored in UserDefaults. UserDefaults is not designed for secure data storage and is kept in plaintext. Keychain can be preferred instead. Why it’s a problem: * UserDefaults data can be dumped easily. * It can be accessed via jailbreak, backup extraction, or debugging tools. * There is no encryption or secure enclave protection. Fintech Impact: In case of device compromise or data leakage: * It can lead to unauthorized access to the user account * Wallet transactions can be misused. 2. Storing PIN as Plaintext (Critical) Location: saveUserCredentials(token:pin:), loadCredentials() Problem: Wallet PIN is stored in plaintext without any protection (hash/encryption). Why it’s a problem: * The PIN is directly readable. * It can be extracted from memory or disk. Fintech Impact: * The most critical data that verifies the user’s financial operations can be directly compromised. * This is a severe security violation and may be against regulations. 3. Logout Does Not Clear Persisted Data (Critical) Location: logout() func logout() { currentToken = nil walletPin = nil } Problem: Logout only clears in-memory data, but persistent data in UserDefaults is not removed. Why it’s a problem: * When the app is reopened, data can be loaded again with loadCredentials(). * The user thinks they logged out, but the session effectively continues. Fintech Impact: * On shared devices, other users may access the account. * This seriously violates security expectations. 4. Sensitive Data Stored in Memory Unnecessarily Location: Class properties var currentToken: String? var walletPin: String? Problem: Sensitive data is kept in memory for a long time inside a singleton. Why it’s a problem: * It is accessible in memory dump attacks. * Data lifecycle is not controlled. Fintech Impact: * Keeping critical data like token and PIN in memory unnecessarily creates risk. * This risk increases especially when the app runs in background. 5. Credentials Loaded Without Biometric Enforcement Location: loadCredentials() func loadCredentials() -> Bool { if let token = UserDefaults.standard.string(forKey: "auth_token"), let pin = UserDefaults.standard.string(forKey: "wallet_pin") { Problem: Stored credentials are loaded directly without any biometric verification. Why it’s a problem: * Biometric authentication is not mandatory. * Security flow is not enforced. Fintech Impact: * Anyone who gets the device can directly access user data. * Biometric usage loses its meaning. 6. Incorrect Biometric Policy Usage Location: authenticateWithBiometrics(completion:) context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) Problem: .deviceOwnerAuthentication policy is used. This allows passcode fallback. Why it’s a problem: * Face ID / Touch ID is not strictly required. * Security level is reduced. Fintech Impact: * If the business requirement is biometric-only authentication, this creates a serious gap. * Access may be granted with weaker authentication. 7. Biometric Authentication Not Tied to Secure Data Access Location: authenticateWithBiometrics(completion:) Problem: Biometric verification result is not connected to credential access. Why it’s a problem: * Authentication only returns a boolean. * It is not integrated with secure storage (for example Keychain). Fintech Impact: * Biometric verification remains only “cosmetic”. * Actual data access is not protected. 8. Deprecated / Unnecessary API Usage Location: saveUserCredentials UserDefaults.standard.synchronize() Problem: synchronize() usage is considered deprecated and is not recommended in modern iOS. Why it’s a problem: * Creates unnecessary performance cost. * Not recommended by Apple. Fintech Impact: * Not a direct security vulnerability, but shows weak production quality. 9. Lack of Error Handling Location: Multiple methods Problem: * Biometric operations do not return detailed errors. * No checks when storage operations fail. * loadCredentials() only returns Bool. Why it’s a problem: * Errors cannot be observed and debugging becomes difficult. * Correct user feedback cannot be provided. Fintech Impact: * Authentication failure scenarios cannot be managed correctly. * Security and user experience are negatively affected. 10. Unnecessary UIKit Import Location: Top of file import UIKit Problem: UIKit is not used in this class. Why it’s a problem: * Unnecessary dependency. * Reduces code cleanliness. Fintech Impact: * No direct impact, but a negative signal for code quality. 11. Thread Safety Concerns Location: Singleton usage static let shared = AuthManager() Problem: Mutable shared state (currentToken, walletPin) is not thread-safe. Why it’s a problem: * Concurrent access from different threads can create data races. Fintech Impact: * Incorrect state management can cause authentication errors. * Can create inconsistencies in critical operations. Do you agree with the problematic points I found in this review? Are there problems I could not detect? If yes, what are they? Answer in the same format I used (Location: Top of file, Problem, Why it’s a problem, Fintech Impact). Also provide sources for your answers. In other words, prove to me that your answer is correct.
```

### 2.2 AI Response (Verbatim)

```text
response prompt

Yes, I agree with most of what you found. Especially UserDefaults usage, plaintext PIN storage, logout not clearing persistent data, biometrics not truly tied to the flow, and synchronize() usage are strong findings. Apple defines UserDefaults as a persistent store for app preferences; for sensitive secrets, Apple recommends Keychain for storing "small secrets" and "passwords" securely. OWASP also explicitly recommends that authentication tokens should not be kept in NSUserDefaults without additional protection.
A small note: overlap between items 1 and 2 is normal. “Wrong storage location” and “plaintext storage” are separate risk categories, so keeping them as separate findings is valid. Similarly, items 6 and 7 are related but not the same: one is wrong policy selection, the other is not binding biometric outcome to secure data access. Apple’s deviceOwnerAuthentication policy includes passcode and, on some devices, companion authentication options in addition to biometrics; if you want biometric-only, you should use deviceOwnerAuthenticationWithBiometrics.
Additional issues you may have missed:
Additional Potential Issues
12. Missing LocalAuthentication Import / Non-compilable Snippet
Location: Top of file / authenticateWithBiometrics(completion:)

import Foundation
import UIKit
// missing: import LocalAuthentication

Problem:
The code uses LAContext but does not import LocalAuthentication. In this state, the snippet will not compile. Also, the if context.canEvaluatePolicy... and evaluatePolicy call in authenticateWithBiometrics appears syntactically broken.
Why it’s a problem:
* Non-compilable or copy-paste-corrupted security code is a serious quality issue at PR level.
* Especially in critical flows like authentication, compile validity and clarity are baseline expectations.
* Even if review assumes “security intent exists,” code must compile correctly with the right framework and API usage.
Fintech Impact:
* Build/integration issues in the authentication layer may cause the security feature to never run or lead to rushed incorrect fixes in production.
* In a fintech app, this undermines login flow reliability and release quality.
Apple states that LAContext belongs to LocalAuthentication and biometric/local auth integration is done through this framework.

13. Missing Face ID Usage Description
Location: App configuration / biometric feature dependency
Problem:
The code intends Face ID / Touch ID login, but in an iOS app that uses Face ID, NSFaceIDUsageDescription is required. There is no indication of this requirement in the snippet or explanation.
Why it’s a problem:
* Apps using Face ID must declare usage purpose in Info.plist.
* If missing, app behavior/user experience may break; per Apple docs, app may terminate when trying to access Face ID without this purpose string.
Fintech Impact:
* A critical login method like biometric authentication may fail unexpectedly on device.
* This can reduce user trust; a “secure login” feature appears unstable.
Apple clearly states NSFaceIDUsageDescription must be present in Info.plist for Face ID usage.

14. Singleton Is Not Actually Enforced
Location: Class definition

class AuthManager {
    static let shared = AuthManager()
}

Problem:
The class is designed “like a singleton” but there is no private init(). Therefore, other parts of the app can still create new instances with AuthManager().
Why it’s a problem:
* If single source of truth is intended for global auth state, it is not guaranteed.
* If one place uses shared and another creates a new instance, state gets fragmented; currentToken and walletPin can diverge across instances.
Fintech Impact:
* Fragmented auth state can cause inconsistencies in logout/login flows.
* In payment, wallet unlock, token refresh and similar flows, wrong user state can create serious trust and integrity issues.
This is a direct architectural issue observable in the code itself; no external source is required.

15. No Secure Storage Access Control Policy
Location: saveUserCredentials(token:pin:) and overall storage design
Problem:
The code only writes data somewhere, but defines no access-control policy for storage security level. Even when using Keychain, production wallet apps should define kSecAttrAccessible... and, when necessary, authentication-bound access control (SecAccessControl, kSecUseAuthenticationContext).
Why it’s a problem:
* “Let’s use Keychain” alone is not enough; when the item is accessible and how it is bound to local authentication must also be defined.
* In current design, credentials are tied only to a boolean-success flow; data access itself is not protected by storage policy.
Fintech Impact:
* Without clear lock-state/passcode/biometric access boundaries, sensitive secrets may be accessible under broader-than-intended conditions.
* In fintech products, this becomes a silent design gap: “secure storage exists, but policy is weak.”
Apple explains Keychain item encryption and integration with local auth/access control; OWASP also recommends storing sensitive data in Keychain with strong accessibility and access-control settings.

16. Storing the Wallet PIN May Be Unnecessary by Design
Location: saveUserCredentials(token:pin:)
Problem:
The code seems to store wallet PIN for reuse after biometric login. However, PIN is a “something you know” factor; persistently storing it often weakens the security model. The issue is not only “how it is stored” but in some products whether it should be stored at all.
Why it’s a problem:
* If the goal is step-up authentication, keeping PIN retrievable by the app effectively removes the “something you know” factor.
* A more secure design is to request PIN again or use a different flow with backend/Keychain access control.
Fintech Impact:
* If wallet PIN is persistently stored, second-factor strength for wallet operations is reduced.
* This weakens defense for high-risk actions such as transfers, payment approval, or card management.
OWASP recommends minimizing sensitive data on-device; on iOS, secrets should be stored only when needed and with proper protection.
Short Conclusion
In summary: your review direction is strong. If I were to add must-have additions, the top 4 would be:
* Missing LocalAuthentication import / snippet appears non-compilable
* Missing NSFaceIDUsageDescription requirement for Face ID
* Singleton is not truly enforced (no private init())
* Issue is not only “UserDefaults vs Keychain”; storage access-control policy is also not designed
If you want, in the next message I can rewrite this directly as a single Markdown section in your current document style.
```

### 2.3 Comparison Analysis

### What AI identified that I missed
Some additional problems that I did not detect manually appeared during the AI-assisted review:
* Missing LocalAuthentication import and potential compilation issues. The AI noted that despite using LAContext, the LocalAuthentication framework was not imported, and the related method also looked syntactically incorrect. This is an important issue for code compilability.
* Missing NSFaceIDUsageDescription in Info.plist. The AI emphasized that the required NSFaceIDUsageDescription key might be missing for Face ID usage. This is a configuration gap that can cause biometric authentication to fail at runtime.
* Singleton pattern not properly enforced. It noted that without private init() in AuthManager, singleton behavior is not guaranteed. This can cause inconsistent authentication state across different instances.
* Lack of secure storage access control design. The AI emphasized that using Keychain alone is not enough; access-control policies (for example kSecAttrAccessible, SecAccessControl) should also be defined. This points to a deeper security design gap.
* Storing PIN may be a design flaw itself. The AI noted that storing PIN may be problematic not only technically but also from product design perspective, because it weakens the “something you know” factor.

### What I identified that AI missed
Overall, AI provided a broad technical analysis. However, the areas where my manual review was stronger were:
* Fintech-specific risk analysis. In manual review, I evaluated each issue within fintech context (for example account takeover, unauthorized transaction risk, user trust loss). AI handled these impacts from a more general security perspective.
* Clear prioritization of critical issues. In manual review, critical issues (for example UserDefaults usage, plaintext PIN, missing logout cleanup) were prioritized more explicitly. In AI output, some critical and secondary issues were handled at similar level.

### Did the AI provide any incorrect or misleading feedback?
Most of the AI feedback was accurate and relevant. However, some points require caution:
* Over-generalization in some recommendations. For example, “PIN should never be stored” is not absolutely true for every scenario. This depends on product requirements; secure storage may still be a valid option depending on context.
* Context assumptions beyond given code. Some points like NSFaceIDUsageDescription are app-configuration assumptions not directly visible in the snippet. It is a valid reminder, but cannot be asserted with certainty from this snippet alone.

### Where human judgment was stronger
* Evaluating problems together with product and user impact
* Interpreting risks within fintech context
* Prioritizing and highlighting critical issues
* Assessing gaps not only technically but also from business-logic perspective

### Where AI added value
* Catching framework/configuration gaps that are easy to miss
* Reminding deeper security design topics (access control, Keychain policy)
* Surfacing additional architectural and design issues with broader perspective
* Expanding review scope for a more holistic analysis

### Summary
AI-assisted review was complementary to my manual analysis. Manual review was stronger in identifying and prioritizing critical vulnerabilities and evaluating their fintech impact. AI added value by surfacing easily missed technical details (framework/configuration gaps, access-control design).
Additionally, prompt design directly impacted output quality. Instead of a generic “review this code,” the prompt asked for a strict output format (Location, Problem, Why it’s a problem, Fintech Impact) and requested references. Manual findings were also embedded into the prompt so AI could both validate existing findings and search for additional issues.
This approach helped AI not only produce extra findings, but also support the correctness of my manual analysis and contribute to a deeper security assessment.
"The goal was not only to use AI, but to validate and challenge its output with engineering judgment."
Note: If needed, a more comprehensive evaluation can also be done by checking out the related branch locally and reviewing code in full project context. Tools like OpenAI Codex can further support a broader and deeper review process.

## 3) Corrected Implementation

The following is the production-ready implementation I would approve for a fintech wallet application.
It uses Keychain for sensitive storage, enforces biometric-only authentication, and performs a clean logout by removing persisted credentials.

### AuthCredentials.swift

```swift
import Foundation

// MARK: - AuthCredentials

/// Securely retrieved authentication payload.
///
/// Note:
/// In a real fintech product, sensitive values should stay in memory
/// for the shortest possible time and should not be cached globally.
struct AuthCredentials: Equatable {
    let token: String
    let walletPIN: String
}
```

### AuthError.swift

```swift
import Foundation

// MARK: - AuthError

/// Domain-specific authentication and secure storage errors.
enum AuthError: LocalizedError, Equatable {
    case biometryNotAvailable
    case biometryAuthenticationFailed
    case biometryLockout
    case userCancelledAuthentication
    case invalidStoredData
    case keychainError(status: OSStatus)
    case unexpectedError(String)

    var errorDescription: String? {
        switch self {
        case .biometryNotAvailable:
            return "Biometric authentication is not available on this device."
        case .biometryAuthenticationFailed:
            return "Biometric authentication failed."
        case .biometryLockout:
            return "Biometric authentication is temporarily locked."
        case .userCancelledAuthentication:
            return "Biometric authentication was cancelled by the user."
        case .invalidStoredData:
            return "Stored credentials are invalid or corrupted."
        case .keychainError(let status):
            return "A Keychain operation failed with status: \(status)."
        case .unexpectedError(let message):
            return "Unexpected error: \(message)"
        }
    }
}
```

### KeychainAccessibleItem.swift

```swift
import Foundation

// MARK: - KeychainAccessibleItem

/// Centralized account keys for Keychain entries.
///
/// Keeping keys in one place reduces typo risk and makes maintenance easier.
enum KeychainAccessibleItem {
    static let authToken = "auth_token"
    static let walletPIN = "wallet_pin"
}
```

### KeychainStoring.swift

```swift
import Foundation
import LocalAuthentication
import Security

// MARK: - KeychainStoring

/// Abstraction over Keychain operations.
///
/// This protocol keeps the authentication manager testable and aligned
/// with dependency inversion principles.
protocol KeychainStoring {
    func save(
        _ value: String,
        for account: String,
        accessControl: SecAccessControl
    ) throws

    func read(
        for account: String,
        context: LAContext,
        prompt: String
    ) throws -> String

    func delete(for account: String) throws
}
```

### KeychainService.swift

```swift
import Foundation
import LocalAuthentication
import Security

// MARK: - KeychainService

/// Concrete Keychain implementation for securely storing small secrets.
///
/// Security choices:
/// - Uses Generic Password items
/// - Uses biometric-bound access control
/// - Avoids UserDefaults for sensitive data
final class KeychainService: KeychainStoring {

    // MARK: - Properties

    /// Namespaces Keychain records for this app.
    private let service: String

    // MARK: - Init

    init(service: String = Bundle.main.bundleIdentifier ?? "com.example.fintech.wallet") {
        self.service = service
    }

    // MARK: - Public

    /// Saves a string into Keychain.
    ///
    /// Existing value is removed first to avoid duplicate-item errors.
    func save(
        _ value: String,
        for account: String,
        accessControl: SecAccessControl
    ) throws {
        guard let data = value.data(using: .utf8) else {
            throw AuthError.invalidStoredData
        }

        // Cleanup before re-insert; failures should be surfaced.
        try delete(for: account)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessControl as String: accessControl
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw AuthError.keychainError(status: status)
        }
    }

    /// Reads a string from Keychain using the provided authenticated LAContext.
    ///
    /// Reusing the same context helps tie biometric auth to secure item access.
    func read(
        for account: String,
        context: LAContext,
        prompt: String
    ) throws -> String {
        context.localizedReason = prompt

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecUseAuthenticationContext as String: context
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess else {
            throw AuthError.keychainError(status: status)
        }

        guard
            let data = item as? Data,
            let value = String(data: data, encoding: .utf8)
        else {
            throw AuthError.invalidStoredData
        }

        return value
    }

    /// Deletes an item from Keychain.
    ///
    /// During logout, "item not found" should not fail the whole operation.
    func delete(for account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AuthError.keychainError(status: status)
        }
    }
}
```

### BiometricAuthenticating.swift

```swift
import Foundation
import LocalAuthentication

// MARK: - BiometricAuthenticating

/// Abstraction over biometric authentication.
///
/// Separating this concern makes AuthManager smaller and easier to test.
protocol BiometricAuthenticating {
    func authenticate(reason: String) async throws -> LAContext
}
```

### BiometricAuthenticator.swift

```swift
import Foundation
import LocalAuthentication

// MARK: - BiometricAuthenticator

/// Handles biometric-only authentication.
///
/// Uses `deviceOwnerAuthenticationWithBiometrics`, which is the correct
/// policy when the requirement is Face ID / Touch ID only.
final class BiometricAuthenticator: BiometricAuthenticating {

    // MARK: - Public

    func authenticate(reason: String) async throws -> LAContext {
        let context = LAContext()

        // Hides fallback UI text to keep the flow aligned with biometric-only login.
        context.localizedFallbackTitle = ""

        var error: NSError?

        guard context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        ) else {
            throw AuthError.biometryNotAvailable
        }

        let success = try await evaluateBiometricPolicy(
            context: context,
            reason: reason
        )

        guard success else {
            throw AuthError.biometryAuthenticationFailed
        }

        return context
    }

    // MARK: - Private

    /// Bridges the completion-based LocalAuthentication API to async/await.
    private func evaluateBiometricPolicy(
        context: LAContext,
        reason: String
    ) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            ) { success, error in
                if let error {
                    continuation.resume(throwing: Self.mapBiometricError(error))
                    return
                }

                continuation.resume(returning: success)
            }
        }
    }

    private static func mapBiometricError(_ error: Error) -> AuthError {
        guard let laError = error as? LAError else {
            return .unexpectedError(error.localizedDescription)
        }

        switch laError.code {
        case .userCancel, .appCancel, .systemCancel:
            return .userCancelledAuthentication
        case .biometryLockout:
            return .biometryLockout
        default:
            return .biometryAuthenticationFailed
        }
    }
}
```

### AuthManaging.swift

```swift
import Foundation

// MARK: - AuthManaging

/// Public contract for secure authentication management.
protocol AuthManaging {
    func saveUserCredentials(token: String, pin: String) throws
    func loadCredentialsAfterBiometricAuth(reason: String) async throws -> AuthCredentials
    func logout() throws
}
```

### AuthManager.swift

```swift
import Foundation
import LocalAuthentication
import Security

// MARK: - AuthManager

/// Production-ready secure authentication manager for a fintech wallet app.
///
/// Responsibilities:
/// - Save sensitive data in Keychain
/// - Enforce biometric-only authentication before secure reads
/// - Perform a real logout by clearing persisted secrets
///
/// Design notes:
/// - No global mutable in-memory token/PIN cache
/// - Dependency-injected collaborators for testability
/// - Small, focused methods
final class AuthManager: AuthManaging {

    // MARK: - Properties

    private let keychain: KeychainStoring
    private let biometricAuthenticator: BiometricAuthenticating

    // MARK: - Init

    init(
        keychain: KeychainStoring = KeychainService(),
        biometricAuthenticator: BiometricAuthenticating = BiometricAuthenticator()
    ) {
        self.keychain = keychain
        self.biometricAuthenticator = biometricAuthenticator
    }

    // MARK: - Public

    /// Saves the authentication token and wallet PIN securely in Keychain.
    ///
    /// Security rationale:
    /// - Data is protected with access control tied to the current biometric set
    /// - If biometric enrollment changes, access is invalidated
    /// - Values are not mirrored to UserDefaults
    func saveUserCredentials(token: String, pin: String) throws {
        let accessControl = try makeBiometricAccessControl()

        do {
            try keychain.save(
                token,
                for: KeychainAccessibleItem.authToken,
                accessControl: accessControl
            )

            try keychain.save(
                pin,
                for: KeychainAccessibleItem.walletPIN,
                accessControl: accessControl
            )
        } catch let authError as AuthError {
            // Roll back partial writes to avoid inconsistent storage state.
            try? keychain.delete(for: KeychainAccessibleItem.authToken)
            try? keychain.delete(for: KeychainAccessibleItem.walletPIN)
            throw authError
        } catch {
            try? keychain.delete(for: KeychainAccessibleItem.authToken)
            try? keychain.delete(for: KeychainAccessibleItem.walletPIN)
            throw AuthError.unexpectedError(error.localizedDescription)
        }
    }

    /// Authenticates the user with biometrics only, then reads credentials from Keychain.
    ///
    /// This is intentionally async/throws to keep the call site clean and modern.
    func loadCredentialsAfterBiometricAuth(
        reason: String = "Authenticate to access your wallet"
    ) async throws -> AuthCredentials {
        let context = try await biometricAuthenticator.authenticate(reason: reason)

        do {
            let token = try keychain.read(
                for: KeychainAccessibleItem.authToken,
                context: context,
                prompt: reason
            )

            let pin = try keychain.read(
                for: KeychainAccessibleItem.walletPIN,
                context: context,
                prompt: reason
            )

            return AuthCredentials(token: token, walletPIN: pin)
        } catch let authError as AuthError {
            throw authError
        } catch {
            throw AuthError.unexpectedError(error.localizedDescription)
        }
    }

    /// Clears persisted credentials from Keychain.
    ///
    /// This is a true logout implementation, unlike the original code
    /// which only cleared in-memory properties.
    func logout() throws {
        do {
            try keychain.delete(for: KeychainAccessibleItem.authToken)
            try keychain.delete(for: KeychainAccessibleItem.walletPIN)
        } catch let authError as AuthError {
            throw authError
        } catch {
            throw AuthError.unexpectedError(error.localizedDescription)
        }
    }

    // MARK: - Private

    /// Creates biometric-bound Keychain access control.
    ///
    /// Security rationale:
    /// - `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` limits access to when
    ///   the device is unlocked and prevents migration to another device
    /// - `.biometryCurrentSet` binds the item to the currently enrolled biometric set
    private func makeBiometricAccessControl() throws -> SecAccessControl {
        var error: Unmanaged<CFError>?

        guard let accessControl = SecAccessControlCreateWithFlags(
            nil,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            .biometryCurrentSet,
            &error
        ) else {
            if let error = error?.takeRetainedValue() {
                throw AuthError.unexpectedError(error.localizedDescription)
            } else {
                throw AuthError.invalidStoredData
            }
        }

        return accessControl
    }
}
```

### AuthManagerUsageExample.swift

```swift
import Foundation

// MARK: - AuthManagerUsageExample

/// Example usage of the production-ready authentication manager.
///
/// This is demonstration code for documentation purposes.
/// In a real app, these calls would likely happen inside a ViewModel,
/// Coordinator, or a dedicated session/authentication flow.
@MainActor
enum AuthManagerUsageExample {

    static func runDemo() async {
        let authManager: AuthManaging = AuthManager()

        do {
            // Simulate securely saving credentials after a successful backend login.
            try authManager.saveUserCredentials(
                token: "sample-auth-token",
                pin: "1234"
            )

            // Later, require biometric-only auth before reading them.
            let credentials = try await authManager.loadCredentialsAfterBiometricAuth(
                reason: "Authenticate to access your wallet"
            )

            _ = credentials
            print("Credentials were loaded securely.")

            // Perform a real logout that deletes persisted data.
            try authManager.logout()

            print("Logout completed successfully.")
        } catch {
            print("Auth flow failed: \(error.localizedDescription)")
        }
    }
}
```
