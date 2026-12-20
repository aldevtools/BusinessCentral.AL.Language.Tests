// Scope: in-scope
// BC versions: 27 series (local de-DE measurement); the corpus CI matrix (27.5, 28.5, 29.0) has not run on this pull request.
// Fixtures used: Probe Observer (codeunit 69160); own tables 76032-76036 and 76059 with their tableextensions 76040-76044
//   and 76060-76062, and the app's
//   Translations/AL Language Coverage Tests.de-DE.xlf.
// Probe: own-app table extension caption cells. A table whose extensions all belong to its own app, and none of them declares a
//   Caption or CaptionML: the app's "Table <table> - Property Caption" unit in its de-DE translation file gives the caption.
//   Under GlobalLanguage 1031, one extension with and without a field, two and three extensions and a table in a namespace are read
//   through TableCaption, RecordRef.Caption, the Get(RecordId) error text and Format(RecordId, 0, 1); Format(RecordId, 0, 9)
//   names the table.
// Values: measured on a local BC 27 series (build 48260.2) setup running with de-DE under GlobalLanguage 1031. They are not
//   pinned by a CI run: each trans-unit id must equal what the AL compiler generates, and a wrong id yields the English text,
//   so the German asserts below fail.

using TlCap.Ns;

table 76032 "TlCap One Ext"
{
    Caption = 'TlCap One Ext';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 76040 "TlCap One Ext Ext" extends "TlCap One Ext"
{
    fields
    {
        field(76040; Note; Text[30]) { }
    }
}

table 76033 "TlCap One No Field"
{
    Caption = 'TlCap One No Field';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 76041 "TlCap One No Field Ext" extends "TlCap One No Field"
{
}

table 76034 "TlCap Two Ext"
{
    Caption = 'TlCap Two Ext';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 76042 "TlCap Two Ext A" extends "TlCap Two Ext"
{
    fields
    {
        field(76042; NoteA; Text[30]) { }
    }
}

tableextension 76043 "TlCap Two Ext B" extends "TlCap Two Ext"
{
}

table 76035 "TlCap Plain"
{
    Caption = 'TlCap Plain';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}


table 76059 "TlCap Three Ext"
{
    Caption = 'TlCap Three Ext';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 76060 "TlCap Three Ext A" extends "TlCap Three Ext"
{
}

tableextension 76061 "TlCap Three Ext B" extends "TlCap Three Ext"
{
}

tableextension 76062 "TlCap Three Ext C" extends "TlCap Three Ext"
{
}

codeunit 76037 "TlCaptionExtendedTable"
{
    Subtype = Test;

    [Test]
    procedure TableCaption_OneExtensionWithField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap One Ext";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Eigene Beschriftung');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_OneExtensionWithField()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap One Ext");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Eigene Beschriftung');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_OneExtensionWithoutField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap One No Field";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Ohne Feld');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_OneExtensionWithoutField()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap One No Field");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Ohne Feld');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_TwoExtensions()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Two Ext";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Zwei Erweiterungen');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_TwoExtensions()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Two Ext");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Zwei Erweiterungen');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_Namespace()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Ns Ext";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Namensraum');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_Namespace()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Ns Ext");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Namensraum');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecordId1_OneExtensionWithField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap One Ext";
        Saved: Integer;
    begin
        R.Init();
        R."No." := 'A';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('recordid_format1', Format(R.RecordId, 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('recordid_format1', 'Eigene Beschriftung: A');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecordId1_OneExtensionWithoutField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap One No Field";
        Saved: Integer;
    begin
        R.Init();
        R."No." := 'A';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('recordid_format1', Format(R.RecordId, 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('recordid_format1', 'Ohne Feld: A');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecordId1_TwoExtensions()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Two Ext";
        Saved: Integer;
    begin
        R.Init();
        R."No." := 'A';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('recordid_format1', Format(R.RecordId, 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('recordid_format1', 'Zwei Erweiterungen: A');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecordId1_Namespace()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Ns Ext";
        Saved: Integer;
    begin
        R.Init();
        R."No." := 'A';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('recordid_format1', Format(R.RecordId, 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('recordid_format1', 'Namensraum: A');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecordId9_Namespace()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Ns Ext";
        Saved: Integer;
    begin
        R.Init();
        R."No." := 'A';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('recordid_format9', Format(R.RecordId, 0, 9));
        GlobalLanguage(Saved);
        Observer.Expect('recordid_format9', '[TlCap.Ns.TlCap Ns Ext]: A');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecordIdError_OtherPlain()
    var
        Observer: Codeunit "Probe Observer";
        Own: Record "TlCap One Ext";
        Other: Record "TlCap Plain";
        Saved: Integer;
    begin
        Other.Init();
        Other."No." := 'X';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Observer.Observe('error_text', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('error_text',
            'Ein RecordID-Wert aus der Tabelle ''Schlicht'' kann nicht mit einem Datensatz aus der Tabelle ''Eigene Beschriftung'' verwendet werden.');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecordIdError_BothExtended()
    var
        Observer: Codeunit "Probe Observer";
        Own: Record "TlCap One Ext";
        Other: Record "TlCap Two Ext";
        Saved: Integer;
    begin
        Other.Init();
        Other."No." := 'X';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Observer.Observe('error_text', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('error_text',
            'Ein RecordID-Wert aus der Tabelle ''Zwei Erweiterungen'' kann nicht mit einem Datensatz aus der Tabelle ''Eigene Beschriftung'' verwendet werden.');
        Observer.Verify();
    end;

    [Test]
    procedure GetRecordIdError_ReceiverExtended()
    var
        Observer: Codeunit "Probe Observer";
        Own: Record "TlCap Plain";
        Other: Record "TlCap One Ext";
        Saved: Integer;
    begin
        Other.Init();
        Other."No." := 'X';
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Observer.Observe('error_text', GetLastErrorText());
        GlobalLanguage(Saved);
        Observer.Expect('error_text',
            'Ein RecordID-Wert aus der Tabelle ''Eigene Beschriftung'' kann nicht mit einem Datensatz aus der Tabelle ''Schlicht'' verwendet werden.');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_ThreeExtensions()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TlCap Three Ext";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'Drei Erweiterungen');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ThreeExtensions()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Three Ext");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'Drei Erweiterungen');
        Observer.Verify();
    end;
}
