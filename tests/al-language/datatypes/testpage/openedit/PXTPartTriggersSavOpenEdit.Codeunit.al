// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: the page triggers of the part, its field triggers and two page extensions are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own tables 76730 and 76731, log codeunit 76732, pages 76733 and 76734, page extensions
//   76735 and 76736, test codeunit 76737
// Probe (al-runner issues 7403 and 6924): what xRec a page extension's OnAfterValidate reads after a row is stored inside a control
//   validation, on a ListPart (AutoSplitKey, DelayedInsert) of a Document page when the PART HAS PAGE TRIGGERS (OnAfterGetRecord,
//   OnNewRecord, OnAfterGetCurrRecord). XRecAfterUpdateInPart.al measures the same part without page triggers.
//   One page extension has OnBeforeValidate and OnAfterValidate on the quantity fields; another has an OnAfterValidate on "No." that
//   calls CurrPage.SaveRecord() (to insert the line before the delayed insert would). The quantity control's own OnValidate calls
//   CurrPage.SaveRecord() (Qty), CurrPage.Update() (Qty2) or nothing (Qty3).
//   Cells: a new line of a host opened with OpenNew; a new line below stored lines of a host opened with OpenEdit; a stored line;
//   "No." (with the SaveRecord) or Ref (without) set before the quantity.
//   A log entry is '<where> <field> rec=<Rec.field> xrec=<xRec.field> xline=<xRec."Line No."> line=<Rec."Line No.">'.
// Measured by the corpus CI matrix (BC 27.5, 28.5, 29.0, run 43078862011); the values are the same on all three.
// BC versions: 27, 28, 29

codeunit 56405 "PXT Part Triggers Sav OpenEdit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PXT Log";

    // Document H1 has the lines 10000 and 20000 (quantities 1 and 2).
    local procedure Seed()
    var
        Head: Record "PXT Head";
        Line: Record "PXT Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        AddLine(10000, 1);
        AddLine(20000, 2);
        Log.Take();
    end;

    local procedure AddLine(LineNo: Integer; Value: Integer)
    var
        Line: Record "PXT Line";
    begin
        Line."Doc No." := 'H1';
        Line."Line No." := LineNo;
        Line.Qty := Value;
        Line.Qty2 := Value;
        Line.Qty3 := Value;
        Line.Insert();
    end;

    local procedure Stored(): Text
    var
        Line: Record "PXT Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Doc No." + '/' + Format(Line."Line No.") + ': ' + Line."No." + ' ' + Line.Ref + ' ' + Format(Line.Qty) + ' ' + Format(Line.Qty2) + ' ' + Format(Line.Qty3) + '; ';
            until Line.Next() = 0;
        if Result = '' then
            exit('no lines');
        exit(Result);
    end;

    local procedure SetFirst(var Doc: TestPage "PXT Doc"; WithSave: Boolean)
    begin
        if WithSave then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
    end;

    local procedure SetQty(var Doc: TestPage "PXT Doc"; QtyIndex: Integer; NewValue: Integer)
    begin
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(NewValue);
            2:
                Doc.Lines.Qty2.SetValue(NewValue);
            3:
                Doc.Lines.Qty3.SetValue(NewValue);
        end;
    end;

    local procedure NewLineBelowStored(var Observer: Codeunit "Probe Observer"; WithSave: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXT Doc";
    begin
        Seed();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.Last();
        Doc.Lines.New();
        Log.Take();
        SetFirst(Doc, WithSave);
        Observer.Observe('first field', Log.Take());
        SetQty(Doc, QtyIndex, 5);
        Observer.Observe('quantity 0 -> 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure StoredLine(var Observer: Codeunit "Probe Observer"; WithSave: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXT Doc";
    begin
        Seed();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Take();
        SetFirst(Doc, WithSave);
        Observer.Observe('first field', Log.Take());
        SetQty(Doc, QtyIndex, 5);
        Observer.Observe('quantity 1 -> 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    [Test]
    procedure OpenEdit_NewLine_ItemNoSaves_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, true, 1);
        Observer.Expect('first field', 'after No. line=0 save; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; after Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NewLine_Ref_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NewLine_ItemNoSaves_Qty3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, true, 3);
        Observer.Expect('first field', 'after No. line=0 save; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty3 rec=5 xrec=0 xline=30000 line=30000; base Qty3 rec=5 xrec=0 xline=30000 line=30000; after Qty3 rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  0 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  0 0 5; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_StoredLine_ItemNoSaves_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StoredLine(Observer, true, 1);
        Observer.Expect('first field', 'after No. line=10000 save; ');
        Observer.Expect('quantity 1 -> 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000: ITEM1  5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('lines after close', 'H1/10000: ITEM1  5 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_StoredLine_Ref_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StoredLine(Observer, false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity 1 -> 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;
}
