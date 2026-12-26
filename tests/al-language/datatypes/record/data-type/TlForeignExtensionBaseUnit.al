// Scope: in-scope
// BC versions: 27 series (local de-DE measurement, build 48260.0/48260.2, under GlobalLanguage 1031); the corpus CI
//   matrix (27.5, 28.5, 29.0) has not run on this pull request.
// Fixtures used: Probe Observer (codeunit 69160); base tables 54151-54159 and 79958-79959 of AL Language XApp C with their
//   Translations/AL Language XApp C.de-DE.xlf units, tableextensions 76038 and 90045-90058 and 50200 in this app, and
//   tableextensions 50201 and 90059 and 91060-91063 in tests/al-language-support; the de-DE files of the extending apps
//   hold no unit for the base table captions.
// Probe: foreign-extension table caption cells. A table whose own app ships a de-DE file with a unit for its caption,
//   extended by tableextensions of other apps that declare no Caption or CaptionML and whose de-DE files hold no unit
//   for that caption, with or without tableextensions of the owning app: under GlobalLanguage 1031 TableCaption and
//   RecordRef.Caption give the owning app's unit, for one, two, three and four foreign extensions from one app or two
//   apps and for an own-app extension beside a foreign one in both object-id orders.
// Values: measured on a local BC 27 series, minor 6, under GlobalLanguage 1031 (probe `Table Caption Own Probe`
//   codeunit 51870 T20-T23 and T27-T44). Not pinned by a CI run on this pull request: each trans-unit id must equal
//   what the AL compiler generates, and a wrong id yields the English text, so the German asserts below fail.

tableextension 76038 "TlCap Foreign Base Ext" extends "TlCap Foreign Base"
{
}

tableextension 90045 "TlCap Two Apps A Ext" extends "TlCap Two Apps A"
{
}

tableextension 90046 "TlCap Two Apps B Ext" extends "TlCap Two Apps B"
{
}

tableextension 90047 "TlCap Three Two Apps Ext A" extends "TlCap Three Foreign Two Apps"
{
}

tableextension 90048 "TlCap Three Two Apps Ext B" extends "TlCap Three Foreign Two Apps"
{
}

tableextension 90049 "TlCap Four Two Apps Ext A" extends "TlCap Four Foreign Two Apps"
{
}

tableextension 90050 "TlCap Four Two Apps Ext B" extends "TlCap Four Foreign Two Apps"
{
}

tableextension 90051 "TlCap Three One App Ext A" extends "TlCap Three Foreign One App"
{
}

tableextension 90052 "TlCap Three One App Ext B" extends "TlCap Three Foreign One App"
{
}

tableextension 90053 "TlCap Three One App Ext C" extends "TlCap Three Foreign One App"
{
}

tableextension 90054 "TlCap Mixed Own First F Ext" extends "TlCap Mixed Own First"
{
}

tableextension 50200 "TlCap Mixed Frgn First F Ext" extends "TlCap Mixed Foreign First"
{
}

tableextension 90056 "TlCap Own Two Foreign Ext" extends "TlCap Own And Two Foreign"
{
}

tableextension 90057 "TlCap Two Foreign Ext A" extends "TlCap Two Foreign"
{
}

tableextension 90058 "TlCap Two Foreign Ext B" extends "TlCap Two Foreign"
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

    [Test]
    procedure TableCaption_ThreeOwnExtensions()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Three Own Ext";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Drei eigene');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ThreeOwnExtensions()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Three Own Ext");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Drei eigene');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_TwoForeignExtensions()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Two Foreign";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Zwei fremde');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_TwoForeignExtensions()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Two Foreign");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Zwei fremde');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_TwoForeignAppsA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Two Apps A";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Zwei Apps A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_TwoForeignAppsA()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Two Apps A");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Zwei Apps A');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_TwoForeignAppsB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Two Apps B";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Zwei Apps B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_TwoForeignAppsB()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Two Apps B");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Zwei Apps B');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_ThreeForeignTwoApps()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Three Foreign Two Apps";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Drei fremde zwei Apps');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ThreeForeignTwoApps()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Three Foreign Two Apps");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Drei fremde zwei Apps');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_FourForeignTwoApps()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Four Foreign Two Apps";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Vier fremde zwei Apps');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_FourForeignTwoApps()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Four Foreign Two Apps");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Vier fremde zwei Apps');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_ThreeForeignOneApp()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Three Foreign One App";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Drei fremde eine App');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ThreeForeignOneApp()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Three Foreign One App");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Drei fremde eine App');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_MixedOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Mixed Own First";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Gemischt eigene zuerst');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_MixedOwnFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Mixed Own First");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Gemischt eigene zuerst');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_MixedForeignFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Mixed Foreign First";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Gemischt fremde zuerst');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_MixedForeignFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Mixed Foreign First");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Gemischt fremde zuerst');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_OwnAndTwoForeign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Own And Two Foreign";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Eigene und zwei fremde');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_OwnAndTwoForeign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Own And Two Foreign");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Eigene und zwei fremde');
        Observer.Verify();
    end;

}
