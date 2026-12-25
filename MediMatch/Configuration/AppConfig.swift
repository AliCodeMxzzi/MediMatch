import Foundation

/// Centralized, read-only configuration for ZETIC Melange and app metadata.
///
/// The personal key is intentionally surfaced through a single accessor so the
/// rest of the app never references it directly. We never log or print this
/// value (see `description`), and it is never stored in source control.
public enum AppConfig {

    // MARK: - ZETIC Melange

    /// Personal key, read from `Secrets.plist` in the app bundle.
    ///
    /// That file is git-ignored; copy `Secrets.example.plist` to create it. If it
    /// is missing, the key is empty and the models report a failed status.
    ///
    /// Treat this value like a credential: never log, print, or surface it in
    /// the UI. The Settings screen exposes a redacted display only.
    fileprivate static let zeticPersonalKey: String = {
        guard
            let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
            let key = plist["ZeticPersonalKey"] as? String
        else { return "" }
        return key.trimmingCharacters(in: .whitespacesAndNewlines)
    }()

    /// Returns the personal key for SDK use only.
    /// Restricted helper so call sites are auditable in code review.
    static func personalKeyForSDK() -> String { zeticPersonalKey }

    /// Redacted form for display in the Privacy dashboard.
    static func redactedPersonalKey() -> String {
        let key = zeticPersonalKey
        guard key.count > 8 else { return "••••" }
        let prefix = key.prefix(4)
        let suffix = key.suffix(4)
        return "\(prefix)••••••••\(suffix)"
    }

    // MARK: - Model identifiers (resolved from the prompt's catalog)

    public enum ModelID {
        /// Llama Prompt Guard — classifies user/system text for prompt
        /// injection or off-topic content. Used for both
        /// `symptom_input_processing` and `condition_mapping` checkpoints.
        public static let promptGuard = "jathin-zetic/llama_prompt_guard"

        /// Gemma 3n E2B IT — primary triage recommender LLM (ZETIC Melange).
        /// Used for `recommendation_system`.
        ///
        /// Note: Other Hugging Face IDs (e.g. `google/gemma-3-4b-it`) may 404 from
        /// Melange until that build is enabled for your account in the dashboard.
        public static let triageRecommender = "google/gemma-3n-E2B-it"
    }

    // MARK: - Triage LLM (ZeticMLangeLLMModel)

    /// Optional Melange **model version** index for the triage LLM (`nil` = latest
    /// served for that `name`). Some registry entries expect a concrete version; see ZETIC docs.
    public static let triageLLMModelVersion: Int? = nil

    // MARK: - Inference modes

    /// Triage ZETIC LLM context (smaller = less RAM on device).
    public static let triageLLMContextTokens = 4096

    /// Hard cap on **generated** tokens per reply (safety net if the model rambles).
    /// Stops early as soon as `MEDIMATCH_JSON` + valid JSON is complete; this only bounds worst case.
    public static let triageLLMMaxOutputTokens = 512

    /// Mapping requested by the prompt: `auto → RUN_AUTO`.
    public static let inferenceModeName = "RUN_AUTO"

    // MARK: - App metadata

    public static let appName = "MediMatch"
    public static let appTagline = "On-device healthcare triage. Private by design."

    /// The medical disclaimer shown wherever triage results are surfaced.
    public static let medicalDisclaimer =
        "MediMatch provides general guidance and is not a substitute for professional medical advice, diagnosis, or treatment. " +
        "Always seek the advice of a qualified health provider with any questions you may have regarding a medical condition. " +
        "If you think you may have a medical emergency, call your local emergency number immediately."
}
