// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/query/devenv-onbeforeopen-query-trigger
// Scope: in-scope
// Facts: in OnBeforeOpen, a column of CurrQuery can be read while a save runs on an open query with a current row, and it
//        gives that row's value. Without a current row, and in the trigger of a second Open of a query that has a current row, the read raises
//        QueryIllegalCallInTrigger.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

table 61953 "VTQ Col Row"
{
    fields { field(1; Id; Integer) { } field(2; Name; Code[20]) { } field(3; Amount; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 61907 "VTQ Col Switch"
{
    SingleInstance = true;

    var
        Col: Integer;
        Seen: Text;

    procedure Reset()
    begin
        Col := 0;
        Seen := 'not armed';
    end;

    procedure Arm(NewCol: Integer)
    begin
        Col := NewCol;
        Seen := 'no run';
    end;

    procedure Column(): Integer
    begin
        exit(Col);
    end;

    procedure Put(Value: Text)
    begin
        Seen := Value;
    end;

    procedure Get(): Text
    begin
        exit(Seen);
    end;
}

query 62008 "VTQ Col Plain"
{
    OrderBy = ascending(Id);
    elements { dataitem(Rows; "VTQ Col Row") { column(Id; Id) { } column(Name; Name) { } } }

    trigger OnBeforeOpen()
    var
        Sw: Codeunit "VTQ Col Switch";
    begin
        case Sw.Column() of
            1:
                begin
                    Sw.Put('reading');
                    Sw.Put('value <' + Format(CurrQuery.Id) + '>');
                end;
            2:
                begin
                    Sw.Put('reading');
                    Sw.Put('value <' + Format(CurrQuery.Name) + '>');
                end;
        end;
    end;
}

query 62009 "VTQ Col Sum"
{
    OrderBy = ascending(Name);
    elements { dataitem(Rows; "VTQ Col Row") { column(Name; Name) { } column(Total; Amount) { Method = Sum; } } }

    trigger OnBeforeOpen()
    var
        Sw: Codeunit "VTQ Col Switch";
    begin
        if Sw.Column() = 1 then begin
            Sw.Put('reading');
            Sw.Put('value <' + Format(CurrQuery.Total) + '>');
        end;
    end;
}

query 62025 "VTQ Col Filter Element"
{
    OrderBy = ascending(Id);
    elements { dataitem(Rows; "VTQ Col Row") { column(Id; Id) { } filter(AmountFilter; Amount) { } } }

    trigger OnBeforeOpen()
    var
        Sw: Codeunit "VTQ Col Switch";
    begin
        if Sw.Column() = 1 then begin
            Sw.Put('reading');
            Sw.Put('value <' + Format(CurrQuery.AmountFilter) + '>');
        end;
    end;
}

codeunit 61908 "Query Column In Trigger"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Sw: Codeunit "VTQ Col Switch";

    local procedure Start()
    var
        Row: Record "VTQ Col Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I * 7;
            Row.Name := 'N' + Format(I);
            Row.Amount := I * 100;
            Row.Insert();
        end;
        Sw.Reset();
        Commit();
        ClearLastError();
    end;

    local procedure DefaultRow()
    var
        Row: Record "VTQ Col Row";
    begin
        Start();
        Row.DeleteAll();
        Row.Init();
        Row.Insert();
        Commit();
    end;

    local procedure SaveReads(var Q: Query "VTQ Col Plain"; Column: Integer; Expected: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Arm(Column);
        Q.SaveAsCsv(Out);
        Assert.AreEqual(Expected, Sw.Get(), 'the column value read in OnBeforeOpen');
    end;

    local procedure SaveRaises(var Q: Query "VTQ Col Plain"; Column: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Arm(Column);
        asserterror Q.SaveAsCsv(Out);
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
        Assert.AreEqual('reading', Sw.Get(), 'the trigger ran up to the column read');
    end;

    [Test]
    procedure Int_CurrentRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        SaveReads(Q, 1, 'value <7>');
    end;

    [Test]
    procedure Int_DefaultValueRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        DefaultRow();
        Q.Open();
        Q.Read();
        SaveReads(Q, 1, 'value <0>');
    end;

    [Test]
    procedure Int_BeforeFirstRead()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        SaveRaises(Q, 1);
    end;

    [Test]
    procedure Int_AfterLastRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        while Q.Read() do;
        SaveRaises(Q, 1);
    end;

    [Test]
    procedure Int_Closed()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.Close();
        SaveRaises(Q, 1);
    end;

    [Test]
    procedure Int_SecondOpen()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        asserterror Q.Open();
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
    end;

    [Test]
    procedure Code_CurrentRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        SaveReads(Q, 2, 'value <N1>');
    end;

    [Test]
    procedure Code_DefaultValueRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        DefaultRow();
        Q.Open();
        Q.Read();
        SaveReads(Q, 2, 'value <>');
    end;

    [Test]
    procedure Code_BeforeFirstRead()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        SaveRaises(Q, 2);
    end;

    [Test]
    procedure Code_AfterLastRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        while Q.Read() do;
        SaveRaises(Q, 2);
    end;

    [Test]
    procedure Code_Closed()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.Close();
        SaveRaises(Q, 2);
    end;

    [Test]
    procedure Code_SecondOpen()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        Sw.Arm(2);
        asserterror Q.Open();
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
    end;

    [Test]
    procedure Int_SecondRow()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.Read();
        SaveReads(Q, 1, 'value <14>');
    end;

    [Test]
    procedure Int_NeverOpened()
    var
        Q: Query "VTQ Col Plain";
    begin
        Start();
        SaveRaises(Q, 1);
    end;

    [Test]
    procedure Int_CurrentRow_SaveAsXml()
    var
        Q: Query "VTQ Col Plain";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        Q.SaveAsXml(Out);
        Assert.AreEqual('value <7>', Sw.Get(), '');
    end;

    [Test]
    procedure Int_CurrentRow_SaveAsJson()
    var
        Q: Query "VTQ Col Plain";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        Q.SaveAsJson(Out);
        Assert.AreEqual('value <7>', Sw.Get(), '');
    end;

    [Test]
    procedure Int_CurrentRow_ResultUsed()
    var
        Q: Query "VTQ Col Plain";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        Assert.AreEqual(true, Q.SaveAsCsv(Out), 'the result of the save');
        Assert.AreEqual('value <7>', Sw.Get(), '');
    end;

    [Test]
    procedure Int_BeforeFirstRead_ResultUsed()
    var
        Q: Query "VTQ Col Plain";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Sw.Arm(1);
        Assert.AreEqual(false, Q.SaveAsCsv(Out), 'the result of the save');
        Assert.AreEqual('reading', Sw.Get(), '');
    end;

    [Test]
    procedure Sum_CurrentRow()
    var
        Q: Query "VTQ Col Sum";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        Q.SaveAsCsv(Out);
        Assert.AreEqual('value <100>', Sw.Get(), '');
    end;

    [Test]
    procedure Sum_BeforeFirstRead()
    var
        Q: Query "VTQ Col Sum";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Sw.Arm(1);
        asserterror Q.SaveAsCsv(Out);
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
    end;

    [Test]
    procedure Sum_AfterLastRow()
    var
        Q: Query "VTQ Col Sum";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        while Q.Read() do;
        Sw.Arm(1);
        asserterror Q.SaveAsCsv(Out);
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
    end;

    [Test]
    procedure Sum_Closed()
    var
        Q: Query "VTQ Col Sum";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Q.Close();
        Sw.Arm(1);
        asserterror Q.SaveAsCsv(Out);
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
    end;

    [Test]
    procedure Sum_DefaultValueRow()
    var
        Q: Query "VTQ Col Sum";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        DefaultRow();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Q.Read();
        Sw.Arm(1);
        Q.SaveAsCsv(Out);
        Assert.AreEqual('value <0>', Sw.Get(), '');
    end;

    [Test]
    procedure FilterElement_FirstOpen()
    var
        Q: Query "VTQ Col Filter Element";
    begin
        Start();
        Sw.Arm(1);
        asserterror Q.Open();
        Assert.AreEqual('QueryIllegalCallInTrigger', GetLastErrorCode(), GetLastErrorText());
        Assert.AreEqual('reading', Sw.Get(), 'the trigger ran up to the filter element read');
    end;
}
