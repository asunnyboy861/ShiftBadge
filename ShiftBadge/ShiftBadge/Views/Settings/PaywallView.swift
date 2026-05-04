import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var purchaseManager = PurchaseManager.shared
    @State private var isPurchasing: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "shield.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#1B3A5C"), Color(hex: "#D4AF37")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .padding(.top, 20)

                    Text("ShiftBadge Premium")
                        .font(.title.bold())

                    Text("Your Shift. Your Badge.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(icon: "clock.fill", text: "Overtime & FLSA 7(k) Tracking")
                        FeatureRow(icon: "palm.tree.fill", text: "Time-Off Balance Management")
                        FeatureRow(icon: "building.columns.fill", text: "Court Appearance Tracking")
                        FeatureRow(icon: "calendar", text: "iOS Calendar Sync")
                        FeatureRow(icon: "square.grid.2x2.fill", text: "Home Screen Widgets")
                        FeatureRow(icon: "clock.badge", text: "Apple Watch App")
                        FeatureRow(icon: "doc.richtext", text: "PDF Report Export")
                        FeatureRow(icon: "infinity", text: "Unlimited Shift Patterns")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        if let monthly = purchaseManager.monthlyProduct {
                            PurchaseButton(title: "Monthly", subtitle: monthly.displayPrice + "/month", isPurchasing: isPurchasing) {
                                purchase(monthly)
                            }
                        }

                        if let yearly = purchaseManager.yearlyProduct {
                            PurchaseButton(title: "Yearly", subtitle: yearly.displayPrice + "/year", isPurchasing: isPurchasing, badge: "SAVE 37%") {
                                purchase(yearly)
                            }
                        }

                        if let lifetime = purchaseManager.lifetimeProduct {
                            PurchaseButton(title: "Lifetime", subtitle: lifetime.displayPrice + " one-time", isPurchasing: isPurchasing, badge: "BEST VALUE") {
                                purchase(lifetime)
                            }
                        }
                    }
                    .padding(.horizontal)

                    Button {
                        Task {
                            await purchaseManager.restorePurchases()
                        }
                    } label: {
                        Text("Restore Purchases")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                await purchaseManager.loadProducts()
            }
        }
    }

    private func purchase(_ product: Product) {
        isPurchasing = true
        Task {
            let success = await purchaseManager.purchase(product)
            isPurchasing = false
            if success {
                dismiss()
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: "#D4AF37"))
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
        }
    }
}

struct PurchaseButton: View {
    let title: String
    let subtitle: String
    let isPurchasing: Bool
    var badge: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(title)
                            .font(.headline)
                        if let badge {
                            Text(badge)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "#D4AF37"))
                                .foregroundColor(.white)
                                .cornerRadius(4)
                        }
                    }
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if isPurchasing {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
        }
        .disabled(isPurchasing)
    }
}
