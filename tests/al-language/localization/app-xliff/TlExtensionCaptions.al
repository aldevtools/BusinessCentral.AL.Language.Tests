// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the TLEC objects of AL Language XApp A, XApp B and XApp C.
// Probe: which caption a page shows when several extensions set a Caption, with and without translation units, under
//   1033 and 1031; the table caption of an extended table of an app without an en-US or de-DE file; a translation file
//   that holds one unit id twice; the error of a failing OnNextRecord on a card with an extension caption.
// local object: the extensions, their captions and their translation units are what is under test.
// Values: measured on a local BC 28 series, minor 5, with standalone apps of the same shapes; not pinned by a CI run
//   before this pull request's own run.

pageextension 60000 "TLEC M Three" extends "TLEC Three"
{
    Caption = 'TLEC Three from main';
}

pageextension 60001 "TLEC M UnitLow" extends "TLEC UnitLow"
{
    Caption = 'TLEC UnitLow from main';
}

pageextension 60002 "TLEC M UnitPage" extends "TLEC UnitPage"
{
    Caption = 'TLEC UnitPage from main';
}

tableextension 67000 "TLEC M Three Ext" extends "TLEC XA Three Table"
{
    fields
    {
        field(60000; "TLEC M Field"; Integer) { Caption = 'TLEC M field'; }
    }
}

page 60000 "TLEC Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "TLEC Part") { ApplicationArea = All; }
        }
    }
}

codeunit 60024 "TlExtension Captions"
{
    Subtype = Test;

    [Test]
    procedure PageCaption_TwoApps_DependentAppWins()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC TwoApps";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC TwoApps from C - 1|TLEC TwoApps from C|TLEC TwoApps from C');
        Observer.Expect('caption1031', 'TLEC TwoApps from C - 1|TLEC TwoApps from C|TLEC TwoApps from C');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_HigherExtensionWithoutCaption()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC LowOnly";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC LowOnly from B - 1|TLEC LowOnly from B|TLEC LowOnly from B');
        Observer.Expect('caption1031', 'TLEC LowOnly from B - 1|TLEC LowOnly from B|TLEC LowOnly from B');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_LowerExtensionWithoutCaption()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC HighOnly";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC HighOnly from C - 1|TLEC HighOnly from C|TLEC HighOnly from C');
        Observer.Expect('caption1031', 'TLEC HighOnly from C - 1|TLEC HighOnly from C|TLEC HighOnly from C');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_ThreeApps_TopmostWins()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC Three";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC Three from main - 1|TLEC Three from main|TLEC Three from main');
        Observer.Expect('caption1031', 'TLEC Three from main - 1|TLEC Three from main|TLEC Three from main');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_OwnAppExtensionAndForeignCaption()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC OwnExt";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC OwnExt from B - 1|TLEC OwnExt from B|TLEC OwnExt from B');
        Observer.Expect('caption1031', 'TLEC OwnExt from B - 1|TLEC OwnExt from B|TLEC OwnExt from B');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_OneAppTwoExtensionsOneCaption()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC OneApp";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC OneApp from B - 1|TLEC OneApp from B|TLEC OneApp from B');
        Observer.Expect('caption1031', 'TLEC OneApp from B - 1|TLEC OneApp from B|TLEC OneApp from B');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_LowerExtensionUnit_HigherWithout()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC UnitLow";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC UnitLow from main - 1|TLEC UnitLow from main|TLEC UnitLow from main');
        Observer.Expect('caption1031', 'TLEC UnitLow from C DE - 1|TLEC UnitLow from C DE|TLEC UnitLow from C DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_HigherExtensionUnit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC UnitHigh";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC UnitHigh from C US - 1|TLEC UnitHigh from C US|TLEC UnitHigh from C US');
        Observer.Expect('caption1031', 'TLEC UnitHigh from C DE - 1|TLEC UnitHigh from C DE|TLEC UnitHigh from C DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_PageUnit_ExtensionWithoutUnit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC UnitPage";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC UnitPage from main - 1|TLEC UnitPage from main|TLEC UnitPage from main');
        Observer.Expect('caption1031', 'TLEC UnitPage own DE - 1|TLEC UnitPage own DE|TLEC UnitPage own DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_PageUnit_NoExtension()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC UnitPageOnly";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1033', Value);
        GlobalLanguage(1031);
        Card.OpenView();
        Value := Card.Caption() + '|' + Card.SeenOpen.Value() + '|' + Card.SeenCur.Value();
        Card.Close();
        Observer.Observe('caption1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('caption1033', 'TLEC UnitPageOnly own US - 1|TLEC UnitPageOnly own US|TLEC UnitPageOnly own US');
        Observer.Expect('caption1031', 'TLEC UnitPageOnly own DE - 1|TLEC UnitPageOnly own DE|TLEC UnitPageOnly own DE');
        Observer.Verify();
    end;

    [Test]
    procedure PartCaption_TwoApps()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "TLEC Host";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Host.OpenView();
        Value := Host.Lines.Caption() + '|' + Host.Lines.SeenOpen.Value();
        Host.Close();
        Observer.Observe('part1033', Value);
        GlobalLanguage(1031);
        Host.OpenView();
        Value := Host.Lines.Caption() + '|' + Host.Lines.SeenOpen.Value();
        Host.Close();
        Observer.Observe('part1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('part1033', 'TLEC Part from C|TLEC Part from C');
        Observer.Expect('part1031', 'TLEC Part from C|TLEC Part from C');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_ThreeExtensionApps()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "TLEC XA Three Table";
        Ref: RecordRef;
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Ref.Open(Database::"TLEC XA Three Table");
        Value := Rec.TableCaption() + '|' + Ref.Caption();
        Ref.Close();
        Observer.Observe('table1033', Value);
        GlobalLanguage(1031);
        Ref.Open(Database::"TLEC XA Three Table");
        Value := Rec.TableCaption() + '|' + Ref.Caption();
        Ref.Close();
        Observer.Observe('table1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('table1033', 'TLEC XA three table caption|TLEC XA three table caption');
        Observer.Expect('table1031', 'TLEC XA three table caption|TLEC XA three table caption');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_OwnAndForeignExtension()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "TLEC XA Own Table";
        Ref: RecordRef;
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Ref.Open(Database::"TLEC XA Own Table");
        Value := Rec.TableCaption() + '|' + Ref.Caption();
        Ref.Close();
        Observer.Observe('table1033', Value);
        GlobalLanguage(1031);
        Ref.Open(Database::"TLEC XA Own Table");
        Value := Rec.TableCaption() + '|' + Ref.Caption();
        Ref.Close();
        Observer.Observe('table1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('table1033', 'TLEC XA own table caption|TLEC XA own table caption');
        Observer.Expect('table1031', 'TLEC XA own table caption|TLEC XA own table caption');
        Observer.Verify();
    end;

    [Test]
    procedure DuplicateUnitId_EnumAndFields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "TLEC XA Three Table";
        Kind: Enum "TLEC XA Enum";
        Value: Text;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        InsertRow();
        GlobalLanguage(1033);
        Kind := Kind::One;
        Value := Format(Kind);
        Kind := Kind::Two;
        Value += '|' + Format(Kind) + '|' + Rec.FieldCaption("TLEC B Field") + '|' + Rec.FieldCaption("TLEC B Second");
        Observer.Observe('dup1033', Value);
        GlobalLanguage(1031);
        Kind := Kind::One;
        Value := Format(Kind);
        Kind := Kind::Two;
        Value += '|' + Format(Kind) + '|' + Rec.FieldCaption("TLEC B Field") + '|' + Rec.FieldCaption("TLEC B Second");
        Observer.Observe('dup1031', Value);
        GlobalLanguage(Saved);
        Observer.Expect('dup1033', 'TLEC XA value caption|TLEC B value caption|TLEC B field|TLEC B second');
        Observer.Expect('dup1031', 'TLEC XA value caption|TLEC B value caption|TLEC B Feld erstes|TLEC B Feld zweites');
        Observer.Verify();
    end;

    [Test]
    procedure NextRecordError_CardWithExtensionCaption()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLEC Next Error";
    begin
        InsertRow();
        Card.OpenEdit();
        Card.First();
        asserterror Card.Next();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'TLEC next failed');
        Observer.Verify();
    end;

    local procedure InsertRow()
    var
        Row: Record "TLEC XA Row";
    begin
        if Row.Get(1) then
            exit;
        Row."No." := 1;
        Row.Insert();
    end;
}
