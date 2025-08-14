import SwiftUI

struct RenewalReminder: Identifiable {
    let id = UUID()
    var name: String
    var icon: String
    var cost: Double
    var renewalDate: Date
    var billingCycle: BillingCycle
    
    enum BillingCycle: String, CaseIterable {
        case monthly = "Monthly"
        case yearly = "Yearly"
    }
    
    var formattedCost: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: NSNumber(value: cost)) ?? "$\(cost)"
    }
    
    var monthlyEquivalent: String? {
        if billingCycle == .yearly {
            return "$\(String(format: "%.1f", cost/12))/m"
        }
        return nil
    }
}

struct ContentView: View {
    @State private var reminders: [RenewalReminder] = []
    @State private var showingAddReminder = false
    @State private var selectedSortOption = "m"
    
    var totalMonthlyCost: Double {
        reminders.reduce(0) { total, reminder in
            let cost = reminder.billingCycle == .monthly ? reminder.cost : reminder.cost / 12
            return total + cost
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    HStack {
                        Text("All Subscriptions")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        HStack(spacing: 20) {
                            Button("/m") {
                                selectedSortOption = "m"
                            }
                            .foregroundColor(selectedSortOption == "m" ? .white : .gray)
                            .background(
                                Circle()
                                    .fill(selectedSortOption == "m" ? .gray.opacity(0.3) : .clear)
                                    .frame(width: 30, height: 30)
                            )
                            
                            Button {
                                // Sort button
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
                    
                    // Stats row
                    HStack(spacing: 12) {
                        StatCard(icon: "#", title: "Active", value: "\(reminders.count)")
                        
                        StatCard(icon: "$", title: "Cost /m", value: String(format: "%.1f", totalMonthlyCost))
                        
                        Button {
                            // Today button
                        } label: {
                            HStack {
                                Text("◎")
                                    .font(.title2)
                                VStack(alignment: .leading) {
                                    Text("Today")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color(hex: "441E3A").cornerRadius(12))
                        }
                    }
                    .padding(.horizontal)
                    
                    Text("Monthly • $\(String(format: "%.1f", totalMonthlyCost))/m")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(reminders) { reminder in
                                SubscriptionCard(reminder: reminder)
                            }
                            .onDelete { indexSet in
                                reminders.remove(atOffsets: indexSet)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddReminder) {
                AddReminderView { name, icon, cost, date, cycle in
                    reminders.append(RenewalReminder(name: name, icon: icon, cost: cost, renewalDate: date, billingCycle: cycle))
                }
            }
        }
    }
}

struct StatCard: View {
    var icon: String
    var title: String
    var value: String
    
    var body: some View {
        HStack {
            Text(icon)
                .font(.title2)
                .fontWeight(.bold)
            VStack(alignment: .leading) {
                Text(value)
                    .fontWeight(.medium)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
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
        let days = Calendar.current.dateComponents([.day], from: Date(), to: reminder.renewalDate).day ?? 0
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else {
            return "\(days) days"
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.red.opacity(0.8))
                    .frame(width: 50, height: 50)
                
                Text(reminder.icon)
                    .font(.title)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.name)
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                HStack {
                    Text("\(reminder.formattedCost)/\(reminder.billingCycle == .monthly ? "m" : "y")")
                        .foregroundColor(.gray)
                    
                    if let monthly = reminder.monthlyEquivalent {
                        Text(monthly)
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(timeUntilRenewal)
                    .foregroundColor(timeUntilRenewal == "Today" ? Color(hex: "FF4A87") :
                                    timeUntilRenewal == "Tomorrow" ? Color(hex: "D3A63B") : .gray)
                    .font(.subheadline)
                
                Rectangle()
                    .fill(timeUntilRenewal == "Today" ? Color(hex: "FF4A87") :
                          timeUntilRenewal == "Tomorrow" ? Color(hex: "D3A63B") : .gray)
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
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var icon = "📱"
    @State private var cost: Double = 9.99
    @State private var date = Date()
    @State private var billingCycle = RenewalReminder.BillingCycle.monthly
    
    var onAdd: (String, String, Double, Date, RenewalReminder.BillingCycle) -> Void

    var body: some View {
        NavigationView {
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
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a
#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
            default:
                <#code#>
            default:
                <#code#>
            }
