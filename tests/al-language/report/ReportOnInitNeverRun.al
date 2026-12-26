// A report variable that is used by a method that runs nothing, and the report never runs: whether OnInitReport and the
// request page's OnInit ran, read by the same test, after the variable went out of scope, and by the next test.
// Log: I = OnInitReport, O = OnInit of the request page. A LaterTest2 case reads what its LaterTest1 case left.
table 95565 "RNR Row"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

report 95565 "RNR Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    dataset
    {
        dataitem(Row; "RNR Row") { }
    }
    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('O');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('I');
    end;

    var
        Log: Codeunit "RNR Log";
}

codeunit 95565 "RNR Log"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Start()
    begin
        Seen := '';
    end;

    procedure Add(Entry: Text)
    begin
        Seen += Entry;
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;
}

codeunit 95566 "RNR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RNR Log";

    [Test]
    procedure SameScope_UseRequestPageRead()
    var
        V: Report "RNR Report";
    begin
        Log.Start();
        if V.UseRequestPage() then;
        Check('IO');
    end;

    [Test]
    procedure OutOfScope_UseRequestPageRead()
    begin
        Log.Start();
        Call_UseRequestPageRead();
        Check('IO');
    end;

    [Test]
    procedure LaterTest1_UseRequestPageRead()
    begin
        Log.Start();
        Call_UseRequestPageRead();
    end;

    [Test]
    procedure LaterTest2_UseRequestPageRead()
    begin
        Check('IO');
    end;

    [Test]
    procedure SameScope_UseRequestPageFalse()
    var
        V: Report "RNR Report";
    begin
        Log.Start();
        V.UseRequestPage(false);
        Check('IO');
    end;

    [Test]
    procedure OutOfScope_UseRequestPageFalse()
    begin
        Log.Start();
        Call_UseRequestPageFalse();
        Check('IO');
    end;

    [Test]
    procedure LaterTest1_UseRequestPageFalse()
    begin
        Log.Start();
        Call_UseRequestPageFalse();
    end;

    [Test]
    procedure LaterTest2_UseRequestPageFalse()
    begin
        Check('IO');
    end;

    [Test]
    procedure SameScope_SetTableView()
    var
        V: Report "RNR Report";
        Row: Record "RNR Row";
    begin
        Log.Start();
        V.SetTableView(Row);
        Check('IO');
    end;

    [Test]
    procedure OutOfScope_SetTableView()
    begin
        Log.Start();
        Call_SetTableView();
        Check('IO');
    end;

    [Test]
    procedure LaterTest1_SetTableView()
    begin
        Log.Start();
        Call_SetTableView();
    end;

    [Test]
    procedure LaterTest2_SetTableView()
    begin
        Check('IO');
    end;

    [Test]
    procedure SameScope_ObjectId()
    var
        V: Report "RNR Report";
    begin
        Log.Start();
        if V.ObjectId(false) = '' then;
        Check('IO');
    end;

    [Test]
    procedure OutOfScope_ObjectId()
    begin
        Log.Start();
        Call_ObjectId();
        Check('IO');
    end;

    [Test]
    procedure LaterTest1_ObjectId()
    begin
        Log.Start();
        Call_ObjectId();
    end;

    [Test]
    procedure LaterTest2_ObjectId()
    begin
        Check('IO');
    end;

    local procedure Call_UseRequestPageRead()
    var
        V: Report "RNR Report";
    begin
        if V.UseRequestPage() then;
    end;

    local procedure Call_UseRequestPageFalse()
    var
        V: Report "RNR Report";
    begin
        V.UseRequestPage(false);
    end;

    local procedure Call_SetTableView()
    var
        V: Report "RNR Report";
        Row: Record "RNR Row";
    begin
        V.SetTableView(Row);
    end;

    local procedure Call_ObjectId()
    var
        V: Report "RNR Report";
    begin
        if V.ObjectId(false) = '' then;
    end;

    local procedure Check(Expected: Text)
    begin
        if Log.Take() <> Expected then
            Error('[[%1]]', Log.Take());
    end;
}
