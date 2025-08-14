import SwiftUI

// MARK: - Model

struct RenewalReminder: Identifiable {
    let id = UUID()
    var name: String
    var icon: String       // emoji or SF Symbol name if you later switch
    var cost: Double
    var renewalDate: Date
    var billingCycle: BillingCycle

    enum BillingCycle: String, CaseIterable, Hashable {
        case monthly = "Monthly"
        case yearly  = "Yearly"
    }

    var formattedCost: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: cost)) ?? "$\(cost)"
    }

    var monthlyEquivalent: String? {
        guard billingCycle == .yearly else { return nil }
        return "$\(String(format: "%.1f", cost / 12))/m"
    }
}

// MARK: - Views

struct ContentView: View {
    @State private var reminders: [RenewalReminder] = []
    @State private var showingAddReminder = false
    @State private var selectedSortOption = "m" // future-ready for /y

    var totalMonthlyCost: Double {
        reminders.reduce(0) { total, r in
            total + (r.billingCycle == .monthly ? r.cost : r.cost / 12)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    header

                    statsRow

                    Text("Monthly • $\(String(format: "%.1f", totalMonthlyCost))/m")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 8)

                    // Use List so .onDelete works
                    List {
                        ForEach(reminders) { reminder in
                            SubscriptionCard(reminder: reminder)
                                .listRowBackground(Color.clear)
                        }
                        .onDelete { indexSet in
                            reminders.remove(atOffsets: indexSet)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
            }
            .sheet(isPresented: $showingAddReminder) {
                AddReminderView { name, icon, cost, date, cycle in
                    reminders.append(.init(name: name,
                                           icon: icon,
                                           cost: cost,
                                           renewalDate: date,
                                           billingCycle: cycle))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Header
    private var header: some View {
        HStack {
            Text("All Subscriptions")
                .font(.title3).bold()
                .foregroundColor(.white)

            Spacer()

            HStack(spacing: 20) {
                Button("/m") { selectedSortOption = "m" }
                    .foregroundColor(selectedSortOption == "m" ? .white : .gray)
                    .background(
                        Circle()
                            .fill(selectedSortOption == "m" ? .gray.opacity(0.3) : .clear)
                            .frame(width: 30, height: 30)
                    )

                Button {
                    // TODO: implement sort menu
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(Circle().fill(Color.gray.opacity(0.3)))
                }

                Button {
                    showingAddReminder = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.gray)
                        .padding(6)
                        .background(Circle().fill(Color.gray.opacity(0.3)))
                }
            }
        }
        .padding()
    }

    // MARK: Stats
    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(icon: "#", title: "Active", value: "\(reminders.count)")
            StatCard(icon: "$", title: "Cost /m", value: String(format: "%.1f", totalMonthlyCost))
            Button {
                // Today button
            } label: {
                HStack {
                    Text("◎").font(.title2)
                    VStack(alignment: .leading) {
                        Text("Today").font(.caption).foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(hex: "441E3A").cornerRadius(12))
            }
        }
        .padding(.horizontal)
    }
}

struct StatCard: View {
    var icon: String
    var title: String
    var value: String

    var body: some View {
        HStack {
            Text(icon).font(.title2).bold()
            VStack(alignment: .leading) {
                Text(value).fontWeight(.medium)
                Text(title).font(.caption).foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.2).cornerRadius(12))
    }
}

struct SubscriptionCard: View {
    var reminder: RenewalReminder

    var timeUntilRenewal: String {
        let comps = Calendar.current.dateComponents([.day], from: Date(), to: reminder.renewalDate)
        let days = comps.day ?? 0
        if days <= 0 { return "Today" }
        if days == 1 { return "Tomorrow" }
        return "\(days) days"
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.red.opacity(0.8))
                    .frame(width: 50, height: 50)
                Text(reminder.icon).font(.title)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.name)
                    .font(.title3).fontWeight(.medium)
                    .foregroundColor(.white)

                HStack {
                    Text("\(reminder.formattedCost)/\(reminder.billingCycle == .monthly ? "m" : "y")")
                        .foregroundColor(.gray)
                    if let monthly = reminder.monthlyEquivalent {
                        Text(monthly).foregroundColor(.gray).font(.caption)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                let colorToday  = Color(hex: "FF4A87")
                let colorSoon   = Color(hex: "D3A63B")
                let colorLater: Color = .gray

                let color = timeUntilRenewal == "Today" ? colorToday :
                            timeUntilRenewal == "Tomorrow" ? colorSoon : colorLater

                Text(timeUntilRenewal)
                    .foregroundColor(color)
                    .font(.subheadline)

                Rectangle()
                    .fill(color)
                    .frame(width: 40, height: 3)
                    .cornerRadius(1.5)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.15))
        .cornerRadius(16)
    }
}

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var icon = "📱"
    @State private var cost: Double = 9.99
    @State private var date = Date()
    @State private var billingCycle = RenewalReminder.BillingCycle.monthly

    var onAdd: (String, String, Double, Date, RenewalReminder.BillingCycle) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Icon", text: $icon)

                HStack {
                    Text("$")
                    TextField("Cost", value: $cost, format: .number)
                        .keyboardType(.decimalPad)
                }

                Picker("Billing Cycle", selection: $billingCycle) {
                    ForEach(RenewalReminder.BillingCycle.allCases, id: \.self) { cycle in
                        Text(cycle.rawValue).tag(cycle)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker("Renewal Date", selection: $date, displayedComponents: .date)
            }
            .navigationTitle("Add Subscription")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(name, icon, cost, date, billingCycle)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Utilities

extension Color {
    /// Initialize Color from hex strings like "FFAA00", "#FFAA00", "FFA", or "CCFFAA00" (ARGB).
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3: // RGB (12-bit, like FFA)
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6: // RRGGBB (24-bit)
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8: // AARRGGBB (32-bit)
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(.sRGB,
                  red: Double(r) / 255.0,
                  green: Double(g) / 255.0,
                  blue: Double(b) / 255.0,
                  opacity: Double(a) / 255.0)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
    .preferredColorScheme(.dark)
}


