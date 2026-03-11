import SwiftUI
import HealthKit

struct ContentView: View {
    @StateObject private var healthManager = HealthKitManager()
    @State private var isAuthorized = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if !isAuthorized {
                        AuthorizationView(requestAuth: {
                            healthManager.requestAuthorization { success in
                                isAuthorized = success
                                if success {
                                    healthManager.fetchRunningData()
                                }
                            }
                        })
                    } else {
                        // 年度统计卡片
                        YearlyStatsCard(stats: healthManager.yearlyStats)
                        
                        // 最近跑步记录
                        RecentRunsSection(runs: healthManager.recentRuns)
                        
                        // 跑步详细统计
                        RunningDetailsView(details: healthManager.runningDetails)
                    }
                }
                .padding()
            }
            .navigationTitle("跑步统计")
            .refreshable {
                healthManager.fetchRunningData()
            }
        }
        .onAppear {
            checkAuthorization()
        }
    }
    
    private func checkAuthorization() {
        healthManager.checkAuthorization { authorized in
            isAuthorized = authorized
            if authorized {
                healthManager.fetchRunningData()
            }
        }
    }
}

// MARK: - 授权视图
struct AuthorizationView: View {
    let requestAuth: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.fill")
                .font(.system(size: 80))
                .foregroundColor(.red)
            
            Text("需要访问健康数据")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("此应用需要访问您的健康数据以统计跑步信息")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: requestAuth) {
                Text("授权访问健康数据")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}

// MARK: - 年度统计卡片
struct YearlyStatsCard: View {
    let stats: YearlyStats
    
    var body: some View {
        VStack(spacing: 15) {
            Text("2026年度统计")
                .font(.title2)
                .fontWeight(.bold)
            
            HStack(spacing: 30) {
                StatItem(title: "总公里", value: String(format: "%.1f", stats.totalDistance), unit: "km")
                StatItem(title: "跑步次数", value: "\(stats.totalRuns)", unit: "次")
            }
            
            HStack(spacing: 30) {
                StatItem(title: "总时长", value: stats.totalDuration, unit: "小时")
                StatItem(title: "平均配速", value: stats.averagePace, unit: "/km")
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(15)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                Text(unit)
                    .font(.caption)
            }
        }
    }
}

// MARK: - 最近跑步记录
struct RecentRunsSection: View {
    let runs: [RunData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("最近跑步记录")
                .font(.headline)
            
            ForEach(runs.prefix(5)) { run in
                RunRow(run: run)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(15)
    }
}

struct RunRow: View {
    let run: RunData
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(formatDate(run.date))
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(run.distance)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(run.duration)
                    .font(.subheadline)
                Text("配速 \(run.pace)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
        Divider()
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - 跑步详细统计
struct RunningDetailsView: View {
    let details: RunningDetails
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("详细统计")
                .font(.headline)
            
            DetailRow(label: "最长距离", value: details.longestRun)
            DetailRow(label: "最长时长", value: details.longestDuration)
            DetailRow(label: "最快配速", value: details.bestPace)
            DetailRow(label: "平均心率", value: details.averageHeartRate)
            DetailRow(label: "总消耗卡路里", value: details.totalCalories)
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(15)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    ContentView()
}
