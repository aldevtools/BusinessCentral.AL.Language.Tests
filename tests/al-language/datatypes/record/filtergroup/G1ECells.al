// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in this file
// Truncate and temporary DeleteAll under a group 1 set on a stored field and a FlowFilter field, and an XmlPort
// export whose group 1 set another variable rewrites while it runs: the rows after the current one follow the set.
// BC versions: measured on 28.5

table 84612 "REC G1E Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Big; BigInteger) { }
        field(4; Cd; Code[10]) { }
        field(5; Flow; Integer) { FieldClass = FlowFilter; }
        field(6; Bl; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 84601 "REC G1E Port"
{
    Direction = Export;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "REC G1E Row")
            {
                fieldelement(Id; Row.Id) { }

                trigger OnAfterGetRecord()
                var
                    Other: Record "REC G1E Row";
                begin
                    if Row.Id = 10 then
                        Rows += '0'
                    else
                        Rows += Format(Row.Id);
                    if Row.Id <> Position then
                        exit;
                    Other.FilterGroup(1);
                    case Writer of
                        'Big':
                            Other.SetView('where(Big=filter(2..3))');
                        'Code':
                            Other.SetRange(Cd, 'B', 'C');
                        'TakeBack':
                            Other.SetRange(Big);
                        'Reset':
                            Other.Reset();
                    end;
                end;
            }
        }
    }

    var
        Rows: Text;
        Writer: Text;
        Position: Integer;

    procedure Configure(NewWriter: Text; NewPosition: Integer)
    begin
        Writer := NewWriter;
        Position := NewPosition;
    end;

    procedure Exported(): Text
    begin
        exit(Rows);
    end;
}

codeunit 84603 "REC G1E Review Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure TakeBack()
    var
        F: Record "REC G1E Row";
    begin
        // A later writer replaces only the field it names: write each field, then remove it.
        F.FilterGroup(1);
        F.SetRange(Tag, 9);
        F.SetRange(Tag);
        F.SetRange(Big, 9);
        F.SetRange(Big);
        F.SetRange(Cd, 'Z');
        F.SetRange(Cd);
        F.SetRange(Flow, 9);
        F.SetRange(Flow);
    end;

    local procedure Fill()
    var
        R: Record "REC G1E Row";
        I: Integer;
        V: Integer;
    begin
        TakeBack();
        for I := 1 to 10 do begin
            if R.Get(I) then
                R.Delete();
            Evaluate(V, CopyStr('2132132143', I, 1));
            R.Id := I;
            if I in [2, 5, 7] then
                R.Tag := 2
            else
                R.Tag := 1;
            R.Big := V;
            R.Cd := CopyStr('ABCD', V, 1);
            R.Insert();
        end;
    end;

    local procedure Left(): Text
    var
        R: Record "REC G1E Row";
        I: Integer;
        Result: Text;
    begin
        for I := 1 to 10 do
            if R.Get(I) then
                if I = 10 then
                    Result += '0'
                else
                    Result += Format(I);
        exit(Result);
    end;

    local procedure Export(Writer: Text; Position: Integer): Text
    var
        Target: Record "REC G1E Row" temporary;
        Port: XmlPort "REC G1E Port";
        Out: OutStream;
    begin
        Target.Bl.CreateOutStream(Out);
        Port.Configure(Writer, Position);
        Port.SetDestination(Out);
        Port.Export();
        exit(Port.Exported());
    end;

    local procedure FillFour()
    var
        R: Record "REC G1E Row";
        I: Integer;
    begin
        TakeBack();
        for I := 1 to 10 do
            if R.Get(I) then
                R.Delete();
        for I := 1 to 4 do begin
            R.Id := I;
            R.Tag := 1 + (I - 1) div 2;
            R.Insert();
        end;
    end;

    [Test]
    procedure TruncateByOtherVariable_SetViewStoredAndFlowFilter()
    var
        Holder: Record "REC G1E Row";
        Other: Record "REC G1E Row";
    begin
        FillFour();
        Holder.FilterGroup(1);
        Holder.SetView('where(Tag=filter(1),Flow=filter(1))');
        Other.Truncate();
        Assert.AreEqual('34', Left(), 'rows left');
    end;

    [Test]
    procedure DeleteAllTemporary_SetViewStoredAndFlowFilter()
    var
        Holder: Record "REC G1E Row";
        Temp: Record "REC G1E Row" temporary;
        I: Integer;
        Result: Text;
    begin
        FillFour();
        for I := 1 to 4 do begin
            Temp.Id := I;
            Temp.Tag := 1 + (I - 1) div 2;
            Temp.Insert();
        end;
        Holder.FilterGroup(1);
        Holder.SetView('where(Tag=filter(1),Flow=filter(1))');
        Temp.DeleteAll();
        TakeBack();
        if Temp.FindSet() then
            repeat
                Result += Format(Temp.Id);
            until Temp.Next() = 0;
        Assert.AreEqual('34', Result, 'temporary rows left');
    end;

    [Test]
    procedure Export_ViewSetRewritten_BigInteger()
    var
        Holder: Record "REC G1E Row";
    begin
        Fill();
        Holder.FilterGroup(1);
        Holder.SetView('where(Big=filter(1..2))');
        Assert.AreEqual('134670', Export('Big', 1), 'exported rows');
    end;

    [Test]
    procedure Export_ViewSetOtherFieldAdded_CodeMerges()
    var
        Holder: Record "REC G1E Row";
    begin
        Fill();
        Holder.FilterGroup(1);
        Holder.SetView('where(Tag=filter(1))');
        Assert.AreEqual('13460', Export('Code', 4), 'exported rows');
    end;

    [Test]
    procedure Export_ViewSetTakenBack_BigInteger()
    var
        Holder: Record "REC G1E Row";
    begin
        Fill();
        Holder.FilterGroup(1);
        Holder.SetView('where(Big=filter(1..2))');
        Assert.AreEqual('124567890', Export('TakeBack', 4), 'exported rows');
    end;

    [Test]
    procedure Export_ViewSetResetByOtherVariable_Kept()
    var
        Holder: Record "REC G1E Row";
    begin
        Fill();
        Holder.FilterGroup(1);
        Holder.SetView('where(Big=filter(1..2))');
        Assert.AreEqual('124578', Export('Reset', 1), 'exported rows');
    end;
}
