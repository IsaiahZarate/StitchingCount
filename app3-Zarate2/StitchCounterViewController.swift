//
//  StitchCounterViewController.swift
//  app3-Zarate2
//
//  Created by Isaiah Zarate on 7/19/25.
//

import UIKit

class StitchCounterViewController: UIViewController {

    @IBOutlet weak var countLabel: UILabel!

    private var count = 0 {
        didSet {
            countLabel.text = "\(count)"
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        count = 0
    }

    @IBAction func incrementTapped(_ sender: UIButton) {
        count += 1
    }

    @IBAction func resetTapped(_ sender: UIButton) {
        count = 0
    }
}
