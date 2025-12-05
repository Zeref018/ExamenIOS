//
//  MovieTableViewCell.swift
//  Examen2
//
//  Created by Mananas on 4/12/25.
//

import UIKit

class MovieTableViewCell: UITableViewCell {
    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!

    func configure(with movie: Movie) {
        titleLabel.text = movie.Title
        yearLabel.text = movie.Year
        posterImageView.loadImage(from: movie.Poster)
    }
}
