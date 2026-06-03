//
//  Model.swift
//  TP.operation.project
//
//  Created by SoftAge on 01/09/25.
//

import Foundation
struct DailyTrendsResponse: Codable {
    let data: [Int]
    let labels: [String]
}

// MARK: - Root Response
struct DashboardResponse: Codable {
    let activeMachines: [Machine]
    let dailyAvg: Double
    let errorDownloads: Int
    let hourlyAvg: Double
    let inactiveMachines: [Machine]
    let liveMachinesCount: Int
    let pendingDownloads: Int
    let todayDownloads: Int
    let todayErrors: Int
    let todayHourlyAvg: Double
    let totalDownloads: Int
    let totalLinks: Int
    let totalMachinesCount: Int

    enum CodingKeys: String, CodingKey {
        case activeMachines = "active_machines"
        case dailyAvg = "daily_avg"
        case errorDownloads = "error_downloads"
        case hourlyAvg = "hourly_avg"
        case inactiveMachines = "inactive_machines"
        case liveMachinesCount = "live_machines_count"
        case pendingDownloads = "pending_downloads"
        case todayDownloads = "today_downloads"
        case todayErrors = "today_errors"
        case todayHourlyAvg = "today_hourly_avg"
        case totalDownloads = "total_downloads"
        case totalLinks = "total_links"
        case totalMachinesCount = "total_machines_count"
    }
}

// MARK: - Machine
struct Machine: Codable {
    let hostname: String
    let inactiveSince: String?
    let lastProcessingCompleted: String?
    let lastProcessingCompletedISO: String?
    let lastSeen: String?
    let lastSeenISO: String?
    let todayDownloads: Int?
    let totalDownloads: Int?

    enum CodingKeys: String, CodingKey {
        case hostname
        case inactiveSince = "inactive_since"
        case lastProcessingCompleted = "last_processing_completed"
        case lastProcessingCompletedISO = "last_processing_completed_iso"
        case lastSeen = "last_seen"
        case lastSeenISO = "last_seen_iso"
        case todayDownloads = "today_downloads"
        case totalDownloads = "total_downloads"
    }
}
struct MachineHourlyData: Codable {
    let machines: [String: [Int]]
    
    // Custom decoder since keys (machine names) are dynamic
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.machines = try container.decode([String: [Int]].self)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(machines)
    }
}
