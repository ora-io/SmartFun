//
//  NumericKeyboardView.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-05-08.
//

import UIKit

class NumericKeyboardView: UIView {

    // MARK: - Public Callbacks
    var onNumberTapped: ((String) -> Void)?
    var onDeleteTapped: (() -> Void)?

    // MARK: - Layout Constants
    private let spacing: CGFloat = 0

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - UI Setup
    private func setupUI() {
        let gridStack = UIStackView()
        gridStack.axis = .vertical
        gridStack.alignment = .fill
        gridStack.distribution = .fillEqually
        gridStack.spacing = spacing
        self.addSubview(gridStack)

        gridStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            gridStack.topAnchor.constraint(equalTo: topAnchor),
            gridStack.bottomAnchor.constraint(equalTo: bottomAnchor),
            gridStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            gridStack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        let numbers: [[String]] = [
            ["1", "2", "3"],
            ["4", "5", "6"],
            ["7", "8", "9"],
            [".", "0", "⌫"]
        ]

        for row in numbers {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.alignment = .fill
            rowStack.distribution = .fillEqually
            rowStack.spacing = spacing

            for item in row {
                let button = createButton(title: item)
                rowStack.addArrangedSubview(button)
            }

            gridStack.addArrangedSubview(rowStack)
        }
    }

    // MARK: - Button Factory
    private func createButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.appFont(size: 32, weight: .semibold)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .systemBackground

        if title == "⌫" {
            button.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        } else if title != "" {
            button.addTarget(self, action: #selector(numberTapped(_:)), for: .touchUpInside)
        } else {
            button.isEnabled = false
        }

        return button
    }

    // MARK: - Actions
    @objc private func numberTapped(_ sender: UIButton) {
        guard let title = sender.currentTitle else { return }
        onNumberTapped?(title)
    }

    @objc private func deleteTapped() {
        onDeleteTapped?()
    }
}
