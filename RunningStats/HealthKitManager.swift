import Foundation
import HealthKit

// MARK: - 数据模型
struct RunData: Identifiable {
    let id = UUID()
    let date: Date
    let distance: String
    let duration: String
    let pace: String
    let heartRate: Int?
    let calories: Double?
}

struct YearlyStats {
    var totalDistance: Double = 0.0
    var totalRuns: Int = 0
    var totalDuration: String = "0.0"
    var averagePace: String = "--:--"
}

struct RunningDetails {
    var longestRun: String = "-- km"
    var longestDuration: String = "-- 分钟"
    var bestPace: String = "--:-- /km"
    var averageHeartRate: String = "-- bpm"
    var totalCalories: String = "-- kcal"
}

// MARK: - HealthKit管理器
class HealthKitManager: ObservableObject {
    @Published var yearlyStats = YearlyStats()
    @Published var recentRuns: [RunData] = []
    @Published var runningDetails = RunningDetails()
    
    private let healthStore = HKHealthStore()
    
    // 检查HealthKit是否可用
    func isHealthDataAvailable() -> Bool {
        return HKHealthStore.isHealthDataAvailable()
    }
    
    // 检查授权状态
    func checkAuthorization(completion: @escaping (Bool) -> Void) {
        guard isHealthDataAvailable() else {
            completion(false)
            return
        }
        
        let typesToRead: Set = [
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.workoutType()
        ]
        
        healthStore.getRequestStatusForAuthorization(toShare: [], read: typesToRead) { status, error in
            DispatchQueue.main.async {
                completion(status == .unnecessary)
            }
        }
    }
    
    // 请求授权
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard isHealthDataAvailable() else {
            print("HealthKit不可用")
            completion(false)
            return
        }
        
        let typesToRead: Set = [
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.workoutType()
        ]
        
        healthStore.requestAuthorization(toShare: [], read: typesToRead) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("授权错误: \(error.localizedDescription)")
                }
                completion(success)
            }
        }
    }
    
    // 获取跑步数据
    func fetchRunningData() {
        fetchYearlyStats()
        fetchRecentRuns()
        fetchDetailedStats()
    }
    
    // MARK: - 年度统计
    private func fetchYearlyStats() {
        let calendar = Calendar.current
        let now = Date()
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: now))!
        let predicate = HKQuery.predicateForSamples(withStart: startOfYear, end: now, options: .strictStartDate)
        
        // 获取跑步类型的训练
        let workoutPredicate = HKQuery.predicateForWorkouts(with: .running)
        let combinedPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [predicate, workoutPredicate])
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: combinedPredicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, samples, error in
            guard let workouts = samples as? [HKWorkout], error == nil else {
                print("获取训练数据错误: \(error?.localizedDescription ?? "未知错误")")
                return
            }
            
            var totalDistance: Double = 0
            var totalDuration: TimeInterval = 0
            
            for workout in workouts {
                totalDistance += workout.totalDistance?.doubleValue(for: .meterUnit(with: .kilo)) ?? 0
                totalDuration += workout.duration
            }
            
            let hours = totalDuration / 3600
            let averagePace = totalDistance > 0 ? totalDuration / (totalDistance * 1000) : 0
            
            DispatchQueue.main.async {
                self.yearlyStats = YearlyStats(
                    totalDistance: totalDistance,
                    totalRuns: workouts.count,
                    totalDuration: String(format: "%.1f", hours),
                    averagePace: self.formatPace(seconds: averagePace)
                )
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - 最近跑步记录
    private func fetchRecentRuns() {
        let calendar = Calendar.current
        let now = Date()
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: now))!
        let predicate = HKQuery.predicateForSamples(withStart: startOfYear, end: now, options: .strictStartDate)
        
        let workoutPredicate = HKQuery.predicateForWorkouts(with: .running)
        let combinedPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [predicate, workoutPredicate])
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: combinedPredicate, limit: 20, sortDescriptors: [sortDescriptor]) { _, samples, error in
            guard let workouts = samples as? [HKWorkout], error == nil else {
                return
            }
            
            var runs: [RunData] = []
            
            for workout in workouts {
                let distance = workout.totalDistance?.doubleValue(for: .meterUnit(with: .kilo)) ?? 0
                let pace = distance > 0 ? workout.duration / (distance * 1000) : 0
                
                let run = RunData(
                    date: workout.startDate,
                    distance: String(format: "%.2f km", distance),
                    duration: self.formatDuration(workout.duration),
                    pace: self.formatPace(seconds: pace),
                    heartRate: nil,
                    calories: workout.totalEnergyBurned?.doubleValue(for: .kilocalorie())
                )
                
                runs.append(run)
            }
            
            DispatchQueue.main.async {
                self.recentRuns = runs
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - 详细统计
    private func fetchDetailedStats() {
        let calendar = Calendar.current
        let now = Date()
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: now))!
        
        let workoutPredicate = HKQuery.predicateForWorkouts(with: .running)
        let datePredicate = HKQuery.predicateForSamples(withStart: startOfYear, end: now, options: .strictStartDate)
        let combinedPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [workoutPredicate, datePredicate])
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: combinedPredicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, samples, error in
            guard let workouts = samples as? [HKWorkout], error == nil else {
                return
            }
            
            var longestDistance: Double = 0
            var longestDuration: TimeInterval = 0
            var bestPace: Double = Double.infinity
            var totalCalories: Double = 0
            
            for workout in workouts {
                let distance = workout.totalDistance?.doubleValue(for: .meterUnit(with: .kilo)) ?? 0
                let duration = workout.duration
                let pace = distance > 0 ? duration / (distance * 1000) : Double.infinity
                
                if distance > longestDistance {
                    longestDistance = distance
                }
                if duration > longestDuration {
                    longestDuration = duration
                }
                if pace < bestPace && pace > 0 {
                    bestPace = pace
                }
                totalCalories += workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()) ?? 0
            }
            
            // 获取平均心率
            self.fetchAverageHeartRate(start: startOfYear, end: now) { heartRate in
                DispatchQueue.main.async {
                    self.runningDetails = RunningDetails(
                        longestRun: String(format: "%.2f km", longestDistance),
                        longestDuration: self.formatDuration(longestDuration),
                        bestPace: bestPace < Double.infinity ? self.formatPace(seconds: bestPace) : "--:--",
                        averageHeartRate: heartRate > 0 ? "\(Int(heartRate)) bpm" : "-- bpm",
                        totalCalories: String(format: "%.0f kcal", totalCalories)
                    )
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - 获取平均心率
    private func fetchAverageHeartRate(start: Date, end: Date, completion: @escaping (Double) -> Void) {
        guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion(0)
            return
        }
        
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: heartRateType, quantitySamplePredicate: predicate, options: .averageQuantity) { _, result, error in
            guard let result = result, let average = result.averageQuantity() else {
                completion(0)
                return
            }
            
            let heartRate = average.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            completion(heartRate)
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - 辅助方法
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    private func formatPace(seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", minutes, secs)
    }
}
