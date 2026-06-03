//
//  ViewController.swift
//  TP.operation.project
//
//  Created by SoftAge on 01/09/25.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var remainingRefreashtime: UILabel!
    @IBOutlet weak var collectionVw: UICollectionView!
    var arrData = ["Total Progress","Downloads Today","Pending for Download","Total Errors","Active Machines","Inactive Machines"]
    var refreshTimer: Timer?
    var remainingSeconds = 60
    var collectionArraydata:DashboardResponse?
    override func viewDidLoad() {
        super.viewDidLoad()
        designConfiguration()
        loadDashboardData()
//        fetchDailyTrendsData()
//        loadMachinesData()
        startAutoRefresh()
       
    }


func designConfiguration(){
    collectionVw.delegate = self
    collectionVw.dataSource = self
    }
    private func startAutoRefresh() {
         // Stop any existing timer before starting a new one
         refreshTimer?.invalidate()
         
         remainingSeconds = 60
         remainingRefreashtime.text = "Refreshing in: \(remainingSeconds)s"
         
         refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
             guard let self = self else { return }
             
             if self.remainingSeconds > 0 {
                 self.remainingSeconds -= 1
                 self.remainingRefreashtime.text = "Refreshing in: \(self.remainingSeconds)s"
             } else {
                 // Time finished → reset to 60 and hit APIs
                 self.remainingSeconds = 60
                 self.remainingRefreashtime.text = "Refreshing..."
                 
                 self.loadDashboardData()
                 self.fetchDailyTrendsData()
                 self.loadMachinesData()
             }
         }
     }
     
     deinit {
         // Cleanup timer when VC is destroyed
         refreshTimer?.invalidate()
     }
 
    
    private func fetchDailyTrendsData() {
        // Show loader before starting API call
        LoaderView.shared.show(message: "Loading...")

        APIManager.shared.fetchDailyTrends { result in
            switch result {
            case .success(let response):
                print("✅ Data: \(response.data)")
                print("✅ Labels: \(response.labels)")

                DispatchQueue.main.async {
                    LoaderView.shared.hide()   // hide loader when data loaded
                    // 🔹 Update UI here
                    // self.myLabel.text = "\(response.data)"
                }

            case .failure(let error):
                print("❌ Error: \(error.localizedDescription)")
                
                DispatchQueue.main.async {
                    LoaderView.shared.hide()   // hide loader on failure too
                    // 🔹 Optionally show an alert
                    // self.showErrorAlert(message: error.localizedDescription)
                }
            }
        }
    }


    
    
    private func loadMachinesData() {
        // Show loader
        LoaderView.shared.show(message: "Loading machines...")

        APIManager.shared.fetchmachinesddata { result in
            DispatchQueue.main.async {
                // Hide loader after API finishes
                LoaderView.shared.hide()
            }
            
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    // Example: print data
                    for (machine, values) in response.machines {
                        print("✅ Machine: \(machine) → Hourly Data: \(values)")
                    }
                    
                    // 👉 Here you can reload your table/collection view
                    // self.tableView.reloadData()
                }
                
            case .failure(let error):
                print("❌ Error fetching machines data: \(error.localizedDescription)")
                // 👉 You could show an alert here if needed
            }
        }
    }
    private func loadDashboardData() {
        // Show loader before starting
        LoaderView.shared.show(message: "Loading...")

        APIManager.shared.fetchDashboarddata { result in
            DispatchQueue.main.async {
                LoaderView.shared.hide() // always hide after response

                switch result {
                case .success(let dashboard):
                    self.collectionArraydata = dashboard
                    print("collection data:\(String(describing: self.collectionArraydata))")
                    self.collectionVw.reloadData()

                case .failure(let error):
                    print("❌ Error: \(error.localizedDescription)")
              
                }
            }
        }
    }


}

extension ViewController: UICollectionViewDelegate,
                          UICollectionViewDataSource,
                          UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrData.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionVw.dequeueReusableCell(withReuseIdentifier: "CollectionViewCell",
                                                    for: indexPath) as! CollectionViewCell
        cell.headinglbl.text = arrData[indexPath.row]
        
        switch indexPath.row {
        case 0:
            let totalDownloads = collectionArraydata?.totalDownloads ?? 0
            let totalLinks = collectionArraydata?.totalLinks ?? 0
            cell.datalbl.text = "\(totalDownloads) of \(totalLinks)"
            
            let progress = (collectionArraydata?.totalLinks ?? 0) > 0
                ? (Double(collectionArraydata?.totalDownloads ?? 0) / Double(collectionArraydata?.totalLinks ?? 0)) * 100
                : 0
            cell.percentlbl.text = String(format: "%.2f %%", progress)
            cell.percentlbl.textColor = #colorLiteral(red: 0.1764705926, green: 0.01176470611, blue: 0.5607843399, alpha: 1)
  
        case 1:
            // hourlyAvg (Double)
            let hourly = collectionArraydata?.hourlyAvg ?? 0.0
            cell.datalbl.text = "\(String(format: "%.2f", hourly)) per hour"
            
            cell.percentlbl.text = "\(collectionArraydata?.todayDownloads ?? 0)"
            cell.percentlbl.textColor = #colorLiteral(red: 0.1764705926, green: 0.01176470611, blue: 0.5607843399, alpha: 1)
            
        case 2:
            let pending = collectionArraydata?.pendingDownloads ?? 0
            cell.datalbl.text = "(\(pending) links pending)"
            let pendingPercent = (collectionArraydata?.totalLinks ?? 0) > 0
                ? (Double(collectionArraydata?.pendingDownloads ?? 0) / Double(collectionArraydata?.totalLinks ?? 0)) * 100
                : 0

            cell.percentlbl.text = String(format: "%.2f %%", pendingPercent)
            cell.percentlbl.textColor = #colorLiteral(red: 0.7254902124, green: 0.4784313738, blue: 0.09803921729, alpha: 1)
            
        case 3:
            // errorDownloads & todayErrors (Int)
            let errors = collectionArraydata?.errorDownloads ?? 0
            let todayErrors = collectionArraydata?.todayErrors ?? 0
            cell.datalbl.text = "\(errors) errors (\(todayErrors) today)"
            
            let processedCount = (collectionArraydata?.totalDownloads ?? 0) + (collectionArraydata?.errorDownloads ?? 0)

            let errorPercent = processedCount > 0
                ? (Double(collectionArraydata?.errorDownloads ?? 0) / Double(processedCount)) * 100
                : 0
            cell.percentlbl.text = String(format: "%.2f %%", errorPercent)

            cell.percentlbl.textColor = #colorLiteral(red: 0.9254902005, green: 0.2352941185, blue: 0.1019607857, alpha: 1)
            
            
        case 4:
            // activeMachines (array count)
            let activeCount = collectionArraydata?.activeMachines.count ?? 0
            cell.datalbl.text = "\(activeCount) machines active"
            let activeMachinePercent = (collectionArraydata?.totalMachinesCount ?? 0) > 0
                ? (Double(collectionArraydata?.liveMachinesCount ?? 0) / Double(collectionArraydata?.totalMachinesCount ?? 0)) * 100
                : 0
            cell.percentlbl.text = String(format: "%.2f %%", activeMachinePercent)
            cell.percentlbl.textColor = .lightGray

            
        case 5:
            // inactiveMachines (array count)
            let inactiveCount = collectionArraydata?.inactiveMachines.count ?? 0
            cell.datalbl.text = "\(inactiveCount) machines inactive"
            let inactive = collectionArraydata?.inactiveMachines.count ?? 0

            let inactiveMachinePercent = (collectionArraydata?.totalMachinesCount ?? 0) > 0
                ? (Double(inactive) / Double(collectionArraydata?.totalMachinesCount ?? 0)) * 100
                : 0
            cell.percentlbl.text = String(format: "%.2f %%", inactiveMachinePercent)
            cell.percentlbl.textColor = .gray
            
        default:
            cell.datalbl.text = ""
        }
        
        return cell
    }

    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let itemsPerRow: CGFloat = 2
        let sectionInsets: CGFloat = 8  // uniform padding on left & right
        let interItemSpacing: CGFloat = 1 // reduced spacing
        
        let totalSpacing = (2 * sectionInsets) + (interItemSpacing * (itemsPerRow - 1))
        
        let itemWidth = (collectionView.bounds.width - totalSpacing) / itemsPerRow
        
        return CGSize(width: itemWidth, height: 200)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
}

