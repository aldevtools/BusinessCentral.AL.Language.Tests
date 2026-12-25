// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// The request page of a report with a source table of three rows: SetValue on a field of the row, then Next() on the last row,
// Previous() on the first row or First() on the first row, then OK or Cancel. Temporary and database row, with and without a
// table OnModify trigger.
// Facts: the move runs no code and sets no error. Next() and Previous() answer false, the page keeps the typed value, and the row
// is written at the close, with OK and with Cancel. First() answers true and shows the stored value: the edit is dropped and
// nothing is written.
//
// Fixtures used: Assert (60021); all other objects are in this file.
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the request page and table trigger shapes are under test, and the tests commit

codeunit 84315 "REP RqMov Log"
{
    SingleInstance = true;
    var
        T: Text;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
}

table 84366 "REP RqMov Row No"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 84367 "REP RqMov Row Code"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnModify()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('tM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
    end;
}

report 84354 "REP RqMov Req TN1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row No";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Id := 3; Rec.Name := 'three'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row No" temporary;
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84355 "REP RqMov Req TN3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row No";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Id := 3; Rec.Name := 'three'; Rec.Insert(); Rec.Get(3);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row No" temporary;
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84356 "REP RqMov Req DN1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row No";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row No";
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84357 "REP RqMov Req DN3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row No";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(3);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row No";
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84358 "REP RqMov Req TC1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row Code";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Id := 3; Rec.Name := 'three'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row Code" temporary;
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84359 "REP RqMov Req TC3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row Code";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Id := 3; Rec.Name := 'three'; Rec.Insert(); Rec.Get(3);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row Code" temporary;
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84360 "REP RqMov Req DC1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row Code";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row Code";
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

report 84361 "REP RqMov Req DC3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqMov Row Code";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(3);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqMov Row Code";
            Log: Codeunit "REP RqMov Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqMov Log";
    begin
        Log.Add('prereport');
    end;
}

codeunit 84316 "REP RqMov Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP RqMov Log";

    [Test]
    [HandlerFunctions('HN01')]
    procedure NoCode_Temp_Next_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN02')]
    procedure NoCode_Temp_Next_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN03')]
    procedure NoCode_Temp_Previous_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN04')]
    procedure NoCode_Temp_Previous_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN05')]
    procedure NoCode_Temp_First_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN06')]
    procedure NoCode_Temp_First_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Temp_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN07')]
    procedure NoCode_Db_Next_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/typed ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN08')]
    procedure NoCode_Db_Next_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; back err= code=; db 1/one 2/two 3/typed ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN09')]
    procedure NoCode_Db_Previous_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/typed 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN10')]
    procedure NoCode_Db_Previous_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; back err= code=; db 1/typed 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN11')]
    procedure NoCode_Db_First_OK()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN12')]
    procedure NoCode_Db_First_Cancel()
    var
        R: Record "REP RqMov Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoCode_Db_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN13')]
    procedure TableOnModify_Temp_Next_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; tM 3 typed was three; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN14')]
    procedure TableOnModify_Temp_Next_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; tM 3 typed was three; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN15')]
    procedure TableOnModify_Temp_Previous_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; tM 1 typed was one; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN16')]
    procedure TableOnModify_Temp_Previous_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; tM 1 typed was one; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN17')]
    procedure TableOnModify_Temp_First_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN18')]
    procedure TableOnModify_Temp_First_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN19')]
    procedure TableOnModify_Db_Next_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; tM 3 typed was three; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/typed ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN20')]
    procedure TableOnModify_Db_Next_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; tM 3 typed was three; qcp rec 3/typed stored 1/one 2/two 3/typed ; invoked err=; back err= code=; db 1/one 2/two 3/typed ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN21')]
    procedure TableOnModify_Db_Previous_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; tM 1 typed was one; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/typed 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN22')]
    procedure TableOnModify_Db_Previous_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav false page typed err=; stored after nav 1/one 2/two 3/three ; tM 1 typed was one; qcp rec 1/typed stored 1/typed 2/two 3/three ; invoked err=; back err= code=; db 1/typed 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN23')]
    procedure TableOnModify_Db_First_OK()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN24')]
    procedure TableOnModify_Db_First_Cancel()
    var
        R: Record "REP RqMov Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqMov Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_First_Cancel');
    end;

    [RequestPageHandler]
    procedure HN01(var P: TestRequestPage "REP RqMov Req TN3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN02(var P: TestRequestPage "REP RqMov Req TN3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN03(var P: TestRequestPage "REP RqMov Req TN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN04(var P: TestRequestPage "REP RqMov Req TN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN05(var P: TestRequestPage "REP RqMov Req TN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN06(var P: TestRequestPage "REP RqMov Req TN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN07(var P: TestRequestPage "REP RqMov Req DN3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN08(var P: TestRequestPage "REP RqMov Req DN3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN09(var P: TestRequestPage "REP RqMov Req DN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN10(var P: TestRequestPage "REP RqMov Req DN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN11(var P: TestRequestPage "REP RqMov Req DN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN12(var P: TestRequestPage "REP RqMov Req DN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN13(var P: TestRequestPage "REP RqMov Req TC3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN14(var P: TestRequestPage "REP RqMov Req TC3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN15(var P: TestRequestPage "REP RqMov Req TC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN16(var P: TestRequestPage "REP RqMov Req TC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN17(var P: TestRequestPage "REP RqMov Req TC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN18(var P: TestRequestPage "REP RqMov Req TC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN19(var P: TestRequestPage "REP RqMov Req DC3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN20(var P: TestRequestPage "REP RqMov Req DC3")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN21(var P: TestRequestPage "REP RqMov Req DC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN22(var P: TestRequestPage "REP RqMov Req DC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Previous(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN23(var P: TestRequestPage "REP RqMov Req DC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN24(var P: TestRequestPage "REP RqMov Req DC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.First(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    local procedure StoredNo() S: Text
    var
        R: Record "REP RqMov Row No";
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id) + '/' + R.Name + ' ';
            until R.Next() = 0;
    end;
    local procedure StoredCode() S: Text
    var
        R: Record "REP RqMov Row Code";
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id) + '/' + R.Name + ' ';
            until R.Next() = 0;
    end;
}
