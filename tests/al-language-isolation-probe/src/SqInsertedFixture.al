namespace ALLanguage.IsolationProbe;

using System.TestTools.TestRunner;

// Fixtures of SqInsertedSequence.al (AL Runner issue 9473).
table 66840 "LT SQT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Cell; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 66841 "LT SQT Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Cell; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        if IsolatedStorage.Contains('SQT') then
            Cell := CopyStr(Cell + '!', 1, 20);
    end;
}

codeunit 66842 "LT SQT Steps"
{
    procedure Write(Cell: Text)
    var
        Row: Record "LT SQT Row";
    begin
        Row.Cell := CopyStr(Cell, 1, 20);
        Row.Insert();
    end;

    procedure WriteTrigger(Cell: Text)
    var
        Row: Record "LT SQT Trigger Row";
    begin
        Row.Cell := CopyStr(Cell, 1, 20);
        Row.Insert(true);
    end;

    procedure Make(SeqName: Text)
    var
        Drawn: BigInteger;
    begin
        NumberSequence.Insert(SeqName, 100, 1);
        Drawn := NumberSequence.Next(SeqName);
    end;

    procedure OpenClose()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT SQT Row");
        Ref.Close();
    end;

    procedure Fail()
    begin
        Error('on purpose');
    end;

    procedure RaiseIsolated()
    begin
        OnIsolated();
    end;

    // The reading of the last test of a cell: the sequence, then the rows of the cell that are left.
    procedure Check(SeqName: Text; Cell: Text; Expected: Text)
    var
        Row: Record "LT SQT Row";
        Actual: Text;
    begin
        Actual := Look(SeqName);
        if Actual <> 'missing' then
            Actual += ' next=' + Format(NumberSequence.Next(SeqName)) + ' then ' + Look(SeqName);
        Row.SetRange(Cell, CopyStr(Cell, 1, 20));
        Actual += ' rows=' + Format(Row.Count());
        if Actual <> Expected then
            Error('%1: expected [%2], got [%3]', Cell, Expected, Actual);
    end;

    local procedure Look(SeqName: Text): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit('cur=' + Format(NumberSequence.Current(SeqName)));
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnIsolated()
    begin
    end;
}

codeunit 66843 "LT SQT Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQT Steps", OnIsolated, '', false, false)]
    local procedure HandleIsolated()
    begin
    end;

    // Runs between two tests of the cells Q1 and Q3*: after test a of Q1, after test b of the Q3 cells.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Test Runner - Mgt", 'OnAfterTestMethodRun', '', false, false)]
    local procedure HandleAfterTest(CodeunitID: Integer; FunctionName: Text[128])
    var
        Steps: Codeunit "LT SQT Steps";
    begin
        case true of
            (CodeunitID = 66864) and (FunctionName = 'Q1a'):
                begin
                    Steps.Write('Q1');
                    Commit();
                end;
            (CodeunitID = 66865) and (FunctionName = 'Q3b'):
                begin
                    Steps.Write('Q3');
                    Commit();
                end;
            (CodeunitID = 66866) and (FunctionName = 'Q3b'):
                Steps.Write('Q3W');
            (CodeunitID = 66867) and (FunctionName = 'Q3b'):
                Commit();
        end;
    end;
}

codeunit 66873 "LT SQT Nothing"
{
}
