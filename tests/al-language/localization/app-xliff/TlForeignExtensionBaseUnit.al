// Scope: in-scope
// BC versions: 27 series (written for the local de-DE measurement of the shape, BC 27.6, GlobalLanguage 1031); the corpus CI
//   matrix (27.5, 28.5, 29.0) has not run on this pull request.
// Fixtures used: Probe Observer (codeunit 69160); base table 54151 "TlCap Foreign Base" of AL Language XApp C with its
//   Translations/AL Language XApp C.de-DE.xlf unit, and tableextension 76038 in this app with its own de-DE file, which holds
//   no unit for that table caption.
// Probe: foreign-extension table caption cells. A table whose own app ships a de-DE file with a unit for its caption,
//   extended by exactly one tableextension of another app that declares no Caption or CaptionML and whose de-DE file holds no
//   unit for that caption: under GlobalLanguage 1031 TableCaption and RecordRef.Caption give the owning app's unit.
// Values: written for the measured shape of BC 27 series, minor 6 under GlobalLanguage 1031 (Culture Probe codeunit 51100
//   P41BaseCaptionForeignExtension: `General Ledger Setup` reads `Finanzbuchhaltung Einrichtung`). Not measured on a local BC
//   for this app and not pinned by a CI run: each trans-unit id must equal what the AL compiler generates, and a wrong id
//   yields the English text, so the German asserts below fail.

tableextension 76038 "TlCap Foreign Base Ext" extends "TlCap Foreign Base"
{
}

codeunit 76039 "TlForeignExtensionBaseUnit"
{
    Subtype = Test;

    [Test]
    procedure TableCaption_ForeignExtension()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Foreign Base";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Fremde Basis');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ForeignExtension()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Foreign Base");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Fremde Basis');
        Observer.Verify();
    end;
}
