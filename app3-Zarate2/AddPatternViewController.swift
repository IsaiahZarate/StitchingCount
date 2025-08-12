//
//  AddPatternViewController.swift
//  app3-Zarate2
//
//  Created by Isaiah Zarate on 7/20/25.
//

import UIKit

protocol AddPatternDelegate: AnyObject {
    func didAddPattern(_ note: CrochetNote)
    func didEditPattern(_ note: CrochetNote, at index: Int)
}

class AddPatternViewController: UIViewController {

    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var instructionsTextView: UITextView!
    @IBOutlet weak var addButton: UIButton!  // Add this outlet for the button
    @IBOutlet weak var titleLabel: UILabel!  // Add this outlet for the title label

    weak var delegate: AddPatternDelegate?
    var existingNote: CrochetNote?
    var existingNoteIndex: Int?
    
    private let placeholderText = "Enter your crochet pattern instructions here..."

    override func viewDidLoad() {
        super.viewDidLoad()

        instructionsTextView.layer.cornerRadius = 8
        instructionsTextView.layer.borderWidth = 1
        instructionsTextView.layer.borderColor = UIColor.systemGray5.cgColor
        
        instructionsTextView.delegate = self

        // Configure UI based on whether we're adding or editing
        if let note = existingNote {
            // Editing mode
            titleTextField.text = note.title
            instructionsTextView.text = note.instructions
            instructionsTextView.textColor = UIColor.label
            titleLabel.text = "Edit Pattern"
            addButton.setTitle("Save", for: .normal)
        } else {
            // Adding mode
            instructionsTextView.text = placeholderText
            instructionsTextView.textColor = UIColor.placeholderText
            titleLabel.text = "Add New Pattern"
            addButton.setTitle("Add Pattern", for: .normal)
        }
    }

    @IBAction func addTapped(_ sender: UIButton) {
        guard let title = titleTextField.text, !title.isEmpty else { return }
        
        let instructions = (instructionsTextView.text == placeholderText) ? "" : instructionsTextView.text ?? ""
        guard !instructions.isEmpty else { return }

        let note = CrochetNote(
            id: existingNote?.id ?? UUID().uuidString,
            title: title,
            instructions: instructions,
            createdAt: existingNote?.createdAt ?? Date()
        )

        if let index = existingNoteIndex {
            delegate?.didEditPattern(note, at: index)
        } else {
            delegate?.didAddPattern(note)
        }

        dismiss(animated: true)
    }

    @IBAction func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}

extension AddPatternViewController: UITextViewDelegate {
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == placeholderText {
            textView.text = ""
            textView.textColor = UIColor.label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = placeholderText
            textView.textColor = UIColor.placeholderText
        }
    }
}
