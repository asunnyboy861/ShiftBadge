import Foundation
import StoreKit

@Observable
final class PurchaseManager {
    static let shared = PurchaseManager()

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isPremium: Bool = false
    var isLoading: Bool = false

    private var transactionListener: Task<Void, Never>?

    let monthlyID = "com.zzoutuo.ShiftBadge.monthly"
    let yearlyID = "com.zzoutuo.ShiftBadge.yearly"
    let lifetimeID = "com.zzoutuo.ShiftBadge.lifetime"

    init() {
        transactionListener = Task {
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await processTransaction(transaction)
                }
            }
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    @MainActor
    func loadProducts() async {
        isLoading = true
        do {
            products = try await Product.products(for: [monthlyID, yearlyID, lifetimeID])
        } catch {
            products = []
        }
        await updatePurchaseStatus()
        isLoading = false
    }

    @MainActor
    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await processTransaction(transaction)
                    return true
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            return false
        }
        return false
    }

    @MainActor
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchaseStatus()
        } catch {}
    }

    private func processTransaction(_ transaction: Transaction) async {
        purchasedProductIDs.insert(transaction.productID)
        isPremium = true
        await transaction.finish()
    }

    private func updatePurchaseStatus() async {
        var purchased: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                purchased.insert(transaction.productID)
            }
        }
        purchasedProductIDs = purchased
        isPremium = !purchased.isEmpty
    }

    var monthlyProduct: Product? {
        products.first { $0.id == monthlyID }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == yearlyID }
    }

    var lifetimeProduct: Product? {
        products.first { $0.id == lifetimeID }
    }
}
