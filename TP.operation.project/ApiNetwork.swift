//
//  ApiNetwork.swift
//  TP.operation.project
//
//  Created by SoftAge on 01/09/25.
//

import Foundation
class APIManager {
    
    static let shared = APIManager()   // Singleton
    private init() {}
    
    private let baseURL = "https://app.softage.net/tp/api"
    
    func fetchDailyTrends(completion: @escaping (Result<DailyTrendsResponse, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/daily_trends") else {
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                let err = NSError(domain: "APIManager",
                                  code: -1,
                                  userInfo: [NSLocalizedDescriptionKey: "No Data"])
                completion(.failure(err))
                return
            }
            
            do {
                let result = try JSONDecoder().decode(DailyTrendsResponse.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
    
    
    
    
    func fetchDashboarddata(completion: @escaping (Result<DashboardResponse, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/stats") else {
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                let err = NSError(domain: "APIManager",
                                  code: -1,
                                  userInfo: [NSLocalizedDescriptionKey: "No Data"])
                completion(.failure(err))
                return
            }
            
            do {
                let result = try JSONDecoder().decode(DashboardResponse.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
    
    
    func fetchmachinesddata(completion: @escaping (Result<MachineHourlyData, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/machine_trends") else {
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                let err = NSError(domain: "APIManager",
                                  code: -1,
                                  userInfo: [NSLocalizedDescriptionKey: "No Data"])
                completion(.failure(err))
                return
            }
            
            do {
                let result = try JSONDecoder().decode(MachineHourlyData.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
    
}
