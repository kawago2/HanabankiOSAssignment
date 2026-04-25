//
//  FilterViewController.swift
//  HanabankiOSAssignment
//
//  Created by kawago on 23/04/26.
//

import UIKit
import SnapKit

final class FilterViewController: UIViewController {
    private let filter: PokemonFilter
    private let onApply: (PokemonFilter) -> Void

    private let titleLabel = UILabel()
    
    private let nameTextField = UITextField()
    private let typeTextField = UITextField()
    private let evolvesFromTextField = UITextField()
    
    private let applyButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)

    init(currentFilter: PokemonFilter, onApply: @escaping (PokemonFilter) -> Void) {
        self.filter = currentFilter
        self.onApply = onApply
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateCurrent()
        setupDismissKeyboard()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        titleLabel.text = "Advanced Search"
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)

        configureTextField(nameTextField, placeholder: "Pokémon Name (e.g., Pikachu)", keyboardType: .default)
        configureTextField(typeTextField, placeholder: "Type (e.g., Colorless, Fire)", keyboardType: .default)
        configureTextField(evolvesFromTextField, placeholder: "Evolves From (e.g., Sentret)", keyboardType: .default)

        applyButton.setTitle("Apply Options", for: .normal)
        applyButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        applyButton.backgroundColor = .systemRed
        applyButton.setTitleColor(.white, for: .normal)
        applyButton.layer.cornerRadius = 12
        applyButton.addTarget(self, action: #selector(didTapApply), for: .touchUpInside)

        resetButton.setTitle("Reset", for: .normal)
        resetButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        resetButton.setTitleColor(.systemRed, for: .normal)
        resetButton.addTarget(self, action: #selector(didTapReset), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            makeFieldStack(label: "Pokémon Name", field: nameTextField),
            makeFieldStack(label: "Pokémon Type", field: typeTextField),
            makeFieldStack(label: "Evolves From", field: evolvesFromTextField),
            applyButton,
            resetButton
        ])
        stack.axis = .vertical
        stack.spacing = 20
        stack.setCustomSpacing(30, after: evolvesFromTextField)

        view.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.leading.trailing.equalToSuperview().inset(24)
        }
        
        applyButton.snp.makeConstraints { make in
            make.height.equalTo(50)
        }
    }

    private func configureTextField(_ textField: UITextField, placeholder: String, keyboardType: UIKeyboardType) {
        textField.placeholder = placeholder
        textField.keyboardType = keyboardType
        textField.borderStyle = .roundedRect
        textField.backgroundColor = .secondarySystemBackground
        textField.delegate = self
    }

    private func makeFieldStack(label: String, field: UITextField) -> UIStackView {
        let l = UILabel()
        l.text = label
        l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.textColor = .secondaryLabel

        field.snp.makeConstraints { make in
            make.height.equalTo(44)
        }

        let st = UIStackView(arrangedSubviews: [l, field])
        st.axis = .vertical
        st.spacing = 8
        return st
    }

    private func populateCurrent() {
        nameTextField.text = filter.name
        typeTextField.text = filter.type
        evolvesFromTextField.text = filter.evolvesFrom
    }

    @objc private func didTapApply() {
        var newFilter = filter
        newFilter.name = nameTextField.text?.trimmingCharacters(in: .whitespaces)
        newFilter.type = typeTextField.text?.trimmingCharacters(in: .whitespaces)
        newFilter.evolvesFrom = evolvesFromTextField.text?.trimmingCharacters(in: .whitespaces)

        onApply(newFilter)
        dismiss(animated: true)
    }

    @objc private func didTapReset() {
        nameTextField.text = nil
        typeTextField.text = nil
        evolvesFromTextField.text = nil
    }

    private func setupDismissKeyboard() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension FilterViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
