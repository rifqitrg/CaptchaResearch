//
//  HomeViewController.swift
//  CaptchaResearch
//
//  Created by rifqi triginandri on 10/12/26.
//

import UIKit

final class HomeViewController: UITableViewController {

    // MARK: - Properties

    private let captchaMethods = CaptchaMethod.allCases

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    // MARK: - Setup

    private func setupView() {
        title = "Slider CAPTCHA Research"

        view.backgroundColor = .systemGroupedBackground

        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CaptchaCell")

        tableView.rowHeight = 76
        tableView.separatorStyle = .singleLine
    }

    // MARK: - UITableViewDataSource

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return captchaMethods.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CaptchaCell",
            for: indexPath
        )

        let method = captchaMethods[indexPath.row]

        var content = cell.defaultContentConfiguration()

        content.text = method.title
        content.secondaryText = method.subtitle
        content.image = UIImage(systemName: method.iconName)
        content.imageProperties.tintColor = .systemBlue

        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let selectedMethod = captchaMethods[indexPath.row]

        let viewController: UIViewController

        switch selectedMethod {

        case .sliderCaptchaThirdParty:
            viewController = SliderCaptchaThirdPartyViewController()

        case .sliderCaptchaCustom:
            viewController = SliderCaptchaCustomViewController()
            
        case .sliderCaptchaRotateCustom:
                viewController = SliderCaptchaRotateViewController()
            
        case .cloudflareTurnstileInvisible:
            viewController = CloudflareTurnstileViewController()
            
        case .cloudflareTurnstileNonInteractive:
            viewController = CloudflareTurnstileNonInteractiveViewController()
            
        }

        navigationController?.pushViewController(
            viewController,
            animated: true
        )
    }
}
