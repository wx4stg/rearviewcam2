//
//  ViewController.swift
//  rearviewcam2
//
//  Created by Sam Gardner on 10/10/24.
//

import UIKit
import AVFoundation

class ViewController: UIViewController {
    
    @IBOutlet var statusLabel: UILabel!
    var discoverySession: AVCaptureDevice.DiscoverySession?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        AVCaptureDevice.requestAccess(for: .video) { granted in
            if granted {
                DispatchQueue.main.async {
                    NotificationCenter.default.addObserver(
                        self,
                        selector: #selector(self.cap_card_connected),
                        name: AVCaptureDevice.wasConnectedNotification,
                        object: nil
                    )
                }
            } else {
                DispatchQueue.main.async {
                    self.statusLabel.text = "Camera permission denied"
                }
            }
        }
        statusLabel.text = "Waiting for capture card connection...";
        discoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.external], mediaType: .video, position: .unspecified)
        // Handle already-connected devices
        if let device = discoverySession?.devices.first {
            statusLabel.text = device.manufacturer;
        }
        NotificationCenter.default.addObserver(self, selector: #selector(cap_card_connected), name: AVCaptureDevice.wasConnectedNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(cap_card_disconnected), name: AVCaptureDevice.wasDisconnectedNotification, object: nil);
    }
    
    @objc func cap_card_connected(notification: Notification) {
        guard let device = notification.object as? AVCaptureDevice else { return }
        if (device.manufacturer == "MACROSILICON") {
            DispatchQueue.main.async {
                self.statusLabel.text = "Ready!";
            }
        }
    }
    
    @objc func cap_card_disconnected(notification: Notification) {
        guard let device = notification.object as? AVCaptureDevice else { return }
        if (device.manufacturer == "MACROSILICON") {
            DispatchQueue.main.async {
                self.statusLabel.text = "Waiting for capture card connection...";
            }
        }
    }
}

