//
//  LoadingCell.swift
//  CatchThemAll
//
//  Created by a.drobot on 05.04.2025.
//

import UIKit

class LoadingCell: UICollectionViewCell {
    static let identifier = "LoadingCell"
    
    let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        activityIndicator.startAnimating()
        activityIndicator.isHidden = false
    }
    
    private func setupViews() {
        contentView.addSubview(activityIndicator)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
        
        activityIndicator.hidesWhenStopped = true
        activityIndicator.startAnimating()
    }
}
