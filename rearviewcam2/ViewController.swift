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
    @IBOutlet var previewView: UIView!

    var discoverySession: AVCaptureDevice.DiscoverySession?
    var captureSession: AVCaptureSession?
    var previewLayer: AVCaptureVideoPreviewLayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        previewView.alpha = 0;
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
        discoverySession?.devices.forEach { device in
            startCapture(device: device);
        }
        NotificationCenter.default.addObserver(self, selector: #selector(cap_card_connected), name: AVCaptureDevice.wasConnectedNotification, object: nil);
        NotificationCenter.default.addObserver(self, selector: #selector(cap_card_disconnected), name: AVCaptureDevice.wasDisconnectedNotification, object: nil);
    }
    
    
    func startCapture(device: AVCaptureDevice) {
        if (device.manufacturer != "MACROSILICON") {
            return
        }
        DispatchQueue.main.async {
            self.statusLabel.text = "Ready!";
        }
        captureSession?.stopRunning();
        
        let session = AVCaptureSession();
        session.beginConfiguration();
        do {
            let deviceInput = try AVCaptureDeviceInput(device: device);
            if session.canAddInput(deviceInput) {
                session.addInput(deviceInput);
            } else {
                DispatchQueue.main.async {
                    self.statusLabel.text = "Can't add device to capture session!";
                }
                return;
            }
        } catch {
            DispatchQueue.main.async {
                self.statusLabel.text = "Failed adding device to capture session!";
            }
            return;
        }
        session.commitConfiguration();
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: session);
        
        
        if let connection = previewLayer.connection,
           connection.isVideoRotationAngleSupported(0) {
            connection.videoRotationAngle = 0;
        } else {
            DispatchQueue.main.async {
                self.statusLabel.text = "Rotation unavailable on layer!";
            }
        }
        if let connection = previewLayer.connection,
           connection.isVideoMirroringSupported {
            connection.automaticallyAdjustsVideoMirroring = false;
            connection.isVideoMirrored = false;
        } else {
            DispatchQueue.main.async {
                self.statusLabel.text = "Mirroring unavailable on layer!";
            }
        }
        
        
        previewLayer.videoGravity = .resize;
        previewLayer.frame = previewView.bounds;
        self.previewLayer?.removeFromSuperlayer();
        self.previewLayer = previewLayer;
        previewView.layer.addSublayer(previewLayer);
        
        captureSession = session;
        session.startRunning();
        
        DispatchQueue.main.async {
            self.previewView.alpha = 1.0;
        }
        
        return;
    }
    
    @objc func cap_card_connected(notification: Notification) {
        guard let device = notification.object as? AVCaptureDevice else { return }
        startCapture(device: device);
    }
    
    @objc func cap_card_disconnected(notification: Notification) {
        guard let device = notification.object as? AVCaptureDevice else { return }
        if (device.manufacturer == "MACROSILICON") {
            DispatchQueue.main.async {
                self.statusLabel.text = "Waiting for capture card connection...";
                self.captureSession?.stopRunning()
                self.previewLayer?.removeFromSuperlayer()
                self.previewView.alpha = 0;
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = previewView.bounds
    }
}

