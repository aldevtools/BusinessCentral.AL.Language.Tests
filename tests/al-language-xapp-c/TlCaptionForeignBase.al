// Scope: in-scope
// Base table of the foreign-extension table caption probe (codeunit 76039 "TlForeignExtensionBaseUnit" in tests/al-language),
// extended there by tableextension 76038. This app ships the de-DE unit for the table caption; the extending app ships a
// de-DE file without a unit for it.
// Fixtures used: Probe Observer (codeunit 69160); table 54151 "TlCap Foreign Base", extended by tableextension 76038 in
//   tests/al-language.
// Probe: foreign-extension table caption cells. A table of an app that ships the language's translation file, extended by
//   exactly one tableextension of another app that declares no Caption or CaptionML and whose translation files hold no unit
//   for the table caption, reads its caption from the owning app's "Table <table> - Property Caption" unit under
//   GlobalLanguage 1031 in TableCaption and RecordRef.Caption.
// Values: written for the measured shape of BC 27 series, minor 6 under GlobalLanguage 1031 (Culture Probe codeunit 51100
//   P41BaseCaptionForeignExtension); not measured on a local BC for this app and not pinned by a CI run on this pull request.

table 54151 "TlCap Foreign Base"
{
    Caption = 'TlCap Foreign Base';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}
