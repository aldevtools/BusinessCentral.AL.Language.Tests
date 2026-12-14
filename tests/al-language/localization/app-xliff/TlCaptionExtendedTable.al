// The caption of a table whose extensions all belong to its own app and none declares a Caption or CaptionML: the owning
// app's `Table <table> - Property Caption` unit gives the caption (TlCaptionExtendedTable.de-DE.xlf). Measured on a de-DE
// BC tenant of the 27 series (build 48260.2) under GlobalLanguage 1031: TableCaption, RecordRef.Caption, the Get(RecordId)
// error text and Format(RecordId, 0, 1) give the German target for one extension with and without a field, two extensions
// and a table in a namespace; Format(RecordId, 0, 9) names the table.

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

codeunit 76050 "TlCaptionExtendedTable"
{
    Subtype = Test;

    [Test]
    procedure TableCaption_OneExtensionWithField()
    var
        R: Record "TlCap One Ext";
    begin
        GlobalLanguage(1031);
        Assert.AreEqual('Eigene Beschriftung', R.TableCaption());
    end;

    [Test]
    procedure RecordRefCaption_OneExtensionWithField()
    var
        RR: RecordRef;
    begin
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap One Ext");
        Assert.AreEqual('Eigene Beschriftung', RR.Caption());
    end;

    [Test]
    procedure TableCaption_OneExtensionWithoutField()
    var
        R: Record "TlCap One No Field";
    begin
        GlobalLanguage(1031);
        Assert.AreEqual('Ohne Feld', R.TableCaption());
    end;

    [Test]
    procedure RecordRefCaption_OneExtensionWithoutField()
    var
        RR: RecordRef;
    begin
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap One No Field");
        Assert.AreEqual('Ohne Feld', RR.Caption());
    end;

    [Test]
    procedure TableCaption_TwoExtensions()
    var
        R: Record "TlCap Two Ext";
    begin
        GlobalLanguage(1031);
        Assert.AreEqual('Zwei Erweiterungen', R.TableCaption());
    end;

    [Test]
    procedure RecordRefCaption_TwoExtensions()
    var
        RR: RecordRef;
    begin
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Two Ext");
        Assert.AreEqual('Zwei Erweiterungen', RR.Caption());
    end;

    [Test]
    procedure TableCaption_Namespace()
    var
        R: Record "TlCap Ns Ext";
    begin
        GlobalLanguage(1031);
        Assert.AreEqual('Namensraum', R.TableCaption());
    end;

    [Test]
    procedure RecordRefCaption_Namespace()
    var
        RR: RecordRef;
    begin
        GlobalLanguage(1031);
        RR.Open(DATABASE::"TlCap Ns Ext");
        Assert.AreEqual('Namensraum', RR.Caption());
    end;

    [Test]
    procedure FormatRecordId1_OneExtensionWithField()
    var
        R: Record "TlCap One Ext";
    begin
        R.Init();
        R."No." := 'A';
        GlobalLanguage(1031);
        Assert.AreEqual('Eigene Beschriftung: A', Format(R.RecordId, 0, 1));
    end;

    [Test]
    procedure FormatRecordId1_OneExtensionWithoutField()
    var
        R: Record "TlCap One No Field";
    begin
        R.Init();
        R."No." := 'A';
        GlobalLanguage(1031);
        Assert.AreEqual('Ohne Feld: A', Format(R.RecordId, 0, 1));
    end;

    [Test]
    procedure FormatRecordId1_TwoExtensions()
    var
        R: Record "TlCap Two Ext";
    begin
        R.Init();
        R."No." := 'A';
        GlobalLanguage(1031);
        Assert.AreEqual('Zwei Erweiterungen: A', Format(R.RecordId, 0, 1));
    end;

    [Test]
    procedure FormatRecordId1_Namespace()
    var
        R: Record "TlCap Ns Ext";
    begin
        R.Init();
        R."No." := 'A';
        GlobalLanguage(1031);
        Assert.AreEqual('Namensraum: A', Format(R.RecordId, 0, 1));
    end;

    [Test]
    procedure FormatRecordId9_Namespace()
    var
        R: Record "TlCap Ns Ext";
    begin
        R.Init();
        R."No." := 'A';
        GlobalLanguage(1031);
        Assert.AreEqual('[TlCap.Ns.TlCap Ns Ext]: A', Format(R.RecordId, 0, 9));
    end;

    [Test]
    procedure GetRecordIdError_OtherPlain()
    var
        Own: Record "TlCap One Ext";
        Other: Record "TlCap Plain";
    begin
        Other.Init();
        Other."No." := 'X';
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Assert.AreEqual(
            'Ein RecordID-Wert aus der Tabelle ''Schlicht'' kann nicht mit einem Datensatz aus der Tabelle ''Eigene Beschriftung'' verwendet werden.',
            GetLastErrorText());
    end;

    [Test]
    procedure GetRecordIdError_BothExtended()
    var
        Own: Record "TlCap One Ext";
        Other: Record "TlCap Two Ext";
    begin
        Other.Init();
        Other."No." := 'X';
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Assert.AreEqual(
            'Ein RecordID-Wert aus der Tabelle ''Zwei Erweiterungen'' kann nicht mit einem Datensatz aus der Tabelle ''Eigene Beschriftung'' verwendet werden.',
            GetLastErrorText());
    end;

    [Test]
    procedure GetRecordIdError_ReceiverExtended()
    var
        Own: Record "TlCap Plain";
        Other: Record "TlCap One Ext";
    begin
        Other.Init();
        Other."No." := 'X';
        GlobalLanguage(1031);
        asserterror Own.Get(Other.RecordId);
        Assert.AreEqual(
            'Ein RecordID-Wert aus der Tabelle ''Eigene Beschriftung'' kann nicht mit einem Datensatz aus der Tabelle ''Schlicht'' verwendet werden.',
            GetLastErrorText());
    end;
}
