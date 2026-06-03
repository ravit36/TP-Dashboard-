//
//  CustomLoder.swift
//  HSRP Circuit Plus
//
//  Created by softage on 18/06/25.
//

import Foundation
import UIKit

enum LoaderType {
    case loading
    case success
    case error
    case info
}

class LoaderView: UIView {
    
    private let backgroundView = UIView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let messageLabel = UILabel()
    private let iconView = UIImageView()
    
    static let shared = LoaderView()
    
    private override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        self.frame = UIScreen.main.bounds
        backgroundColor = UIColor.black.withAlphaComponent(0.3)
        
        backgroundView.backgroundColor = .white
        backgroundView.layer.cornerRadius = 12
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = .systemBlue
        iconView.isHidden = true
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.color = .systemBlue
        
        messageLabel.font = UIFont.systemFont(ofSize: 15)
        messageLabel.textColor = .darkGray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        backgroundView.addSubview(iconView)
        backgroundView.addSubview(activityIndicator)
        backgroundView.addSubview(messageLabel)
        addSubview(backgroundView)
        
        NSLayoutConstraint.activate([
            backgroundView.centerXAnchor.constraint(equalTo: centerXAnchor),
            backgroundView.centerYAnchor.constraint(equalTo: centerYAnchor),
            backgroundView.widthAnchor.constraint(equalToConstant: 200),
            backgroundView.heightAnchor.constraint(equalToConstant: 130),
            
            iconView.topAnchor.constraint(equalTo: backgroundView.topAnchor, constant: 15),
            iconView.centerXAnchor.constraint(equalTo: backgroundView.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30),
            
            activityIndicator.centerXAnchor.constraint(equalTo: backgroundView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 10),
            messageLabel.leftAnchor.constraint(equalTo: backgroundView.leftAnchor, constant: 12),
            messageLabel.rightAnchor.constraint(equalTo: backgroundView.rightAnchor, constant: -12),
            messageLabel.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor, constant: -12)
        ])
    }
    
    func show(message: String, type: LoaderType = .loading, autoHideAfter delay: TimeInterval? = nil) {
        DispatchQueue.main.async {
            if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                
                self.messageLabel.text = message
                
                self.activityIndicator.isHidden = (type != .loading)
                self.iconView.isHidden = (type == .loading)
                
                switch type {
                case .loading:
                    self.iconView.image = nil
                    self.activityIndicator.startAnimating()
                    
                case .success:
                    self.iconView.image = UIImage(systemName: "checkmark.circle.fill")
                    self.iconView.tintColor = .systemGreen
                    
                case .error:
                    self.iconView.image = UIImage(systemName: "xmark.octagon.fill")
                    self.iconView.tintColor = .systemRed
                    
                case .info:
                    self.iconView.image = UIImage(systemName: "info.circle.fill")
                    self.iconView.tintColor = .systemBlue
                }
                
                if self.superview == nil {
                    window.addSubview(self)
                }
                
                // Auto-hide after delay
                if let delay = delay, type != .loading {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.hide()
                    }
                }
            }
        }
    }
    
    func hide() {
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
            self.removeFromSuperview()
        }
    }
}


