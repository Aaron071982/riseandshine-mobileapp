//
//  ClinicalDocumentationServicing.swift
//  RiseAndShine
//
//  Clinical documentation submission service protocol
//

import Foundation

protocol ClinicalDocumentationServicing {
    func submitClinical(submission: RSClinicalSubmission) async throws
}
