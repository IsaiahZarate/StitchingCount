//
//  NotebookViewController.swift
//  app3-Zarate2
//
//  Created by Isaiah Zarate on 7/19/25.
//

import UIKit

class NotebookViewController: UIViewController, UIScrollViewDelegate {

    @IBOutlet weak var patternTitleLabel: UILabel!
    @IBOutlet weak var instructionsTextView: UITextView!
    @IBOutlet weak var segmentedControl: UISegmentedControl!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!

    private var notes: [CrochetNote] = []
    private var activeNoteIndex: Int = 0
    private var customScrollIndicator: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()
        instructionsTextView.isEditable = false
        
        // Configure segmented control for proper scrolling
        setupSegmentedControl()
        
        updateDisplayedPattern()
    }
    
    private func setupSegmentedControl() {
        segmentedControl.apportionsSegmentWidthsByContent = true
        
        for i in 0..<segmentedControl.numberOfSegments {
            segmentedControl.setWidth(120, forSegmentAt: i)
        }
        
        // Hide the built-in scroll indicator and set delegate
        DispatchQueue.main.async {
            if let scrollView = self.segmentedControl.subviews.first(where: { $0 is UIScrollView }) as? UIScrollView {
                scrollView.showsHorizontalScrollIndicator = false
                scrollView.delegate = self
            }
        }
        
        // Create custom scroll indicator
        createCustomScrollIndicator()
    }
    
    private func createCustomScrollIndicator() {
        customScrollIndicator = UIView()
        customScrollIndicator.backgroundColor = UIColor.systemGray3
        customScrollIndicator.layer.cornerRadius = 2
        customScrollIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customScrollIndicator)
        
        NSLayoutConstraint.activate([
            customScrollIndicator.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 4),
            customScrollIndicator.centerXAnchor.constraint(equalTo: segmentedControl.centerXAnchor),
            customScrollIndicator.heightAnchor.constraint(equalToConstant: 4),
            customScrollIndicator.widthAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Only update for segmented control's scroll view
        if scrollView.superview == segmentedControl {
            updateCustomScrollIndicator(scrollView: scrollView)
        }
    }
    
    private func updateCustomScrollIndicator(scrollView: UIScrollView) {
        let contentWidth = scrollView.contentSize.width
        let frameWidth = scrollView.frame.width
        let offsetX = scrollView.contentOffset.x
        
        // Calculate indicator position
        let progress = offsetX / (contentWidth - frameWidth)
        let maxTravel = segmentedControl.frame.width - 60 // 60 is indicator width
        let indicatorX = progress * maxTravel
        
        customScrollIndicator.transform = CGAffineTransform(translationX: indicatorX, y: 0)
    }

    @IBAction func newPatternTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let addVC = storyboard.instantiateViewController(withIdentifier: "AddPatternViewController") as? AddPatternViewController {
            addVC.delegate = self
            addVC.modalPresentationStyle = .formSheet
            present(addVC, animated: true)
        }
    }

    @IBAction func segmentChanged(_ sender: UISegmentedControl) {
        activeNoteIndex = sender.selectedSegmentIndex
        updateDisplayedPattern()
    }

    @IBAction func deleteTapped(_ sender: UIButton) {
        guard notes.indices.contains(activeNoteIndex) else { return }
        notes.remove(at: activeNoteIndex)
        segmentedControl.removeSegment(at: activeNoteIndex, animated: true)

        activeNoteIndex = max(0, activeNoteIndex - 1)
        if segmentedControl.numberOfSegments > 0 {
            segmentedControl.selectedSegmentIndex = activeNoteIndex
        }
        updateDisplayedPattern()
    }

    @IBAction func editTapped(_ sender: UIButton) {
        guard notes.indices.contains(activeNoteIndex) else { return }

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let editVC = storyboard.instantiateViewController(withIdentifier: "AddPatternViewController") as? AddPatternViewController {
            editVC.delegate = self
            editVC.existingNote = notes[activeNoteIndex]
            editVC.existingNoteIndex = activeNoteIndex
            editVC.modalPresentationStyle = .formSheet
            present(editVC, animated: true)
        }
    }

    private func updateDisplayedPattern() {
        guard notes.indices.contains(activeNoteIndex) else {
            patternTitleLabel.text = "No Pattern"
            instructionsTextView.text = ""
            
            // Hide buttons when no patterns exist
            editButton.isHidden = true
            deleteButton.isHidden = true
            return
        }

        let note = notes[activeNoteIndex]
        patternTitleLabel.text = note.title
        instructionsTextView.text = note.instructions
        
        // Show buttons when patterns exist
        editButton.isHidden = false
        deleteButton.isHidden = false
    }
}

extension NotebookViewController: AddPatternDelegate {
    func didAddPattern(_ note: CrochetNote) {
        notes.append(note)
        segmentedControl.insertSegment(withTitle: note.title, at: notes.count - 1, animated: true)
        
        // Apply width to the newly added segment
        segmentedControl.setWidth(120, forSegmentAt: notes.count - 1)
        
        segmentedControl.selectedSegmentIndex = notes.count - 1
        activeNoteIndex = notes.count - 1
        updateDisplayedPattern()
    }

    func didEditPattern(_ note: CrochetNote, at index: Int) {
        notes[index] = note
        segmentedControl.setTitle(note.title, forSegmentAt: index)
        
        // Reapply width in case the title changed significantly
        segmentedControl.setWidth(120, forSegmentAt: index)
        
        updateDisplayedPattern()
    }
}
