//
//  CollectionViewCell.swift
//  TP.operation.project
//
//  Created by SoftAge on 01/09/25.
//

import UIKit

class CollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var Vw: UIView!
    
    @IBOutlet weak var headinglbl: UILabel!
    @IBOutlet weak var percentlbl: UILabel!
    @IBOutlet weak var datalbl: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Style your main view
        Vw.backgroundColor = .white
        Vw.layer.cornerRadius = 8
        Vw.layer.masksToBounds = false
        
        // Add subtle shadow
        Vw.layer.shadowColor = UIColor.black.cgColor
        Vw.layer.shadowOpacity = 0.1
        Vw.layer.shadowOffset = CGSize(width: 0, height: 2)
        Vw.layer.shadowRadius = 4
    }
    
    
    
}
