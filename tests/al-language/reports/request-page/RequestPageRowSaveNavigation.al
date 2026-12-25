// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// The request page of a report with a source table: SetValue on a row, then Next, Previous or First on the test page, then OK or
// Cancel. Temporary and database source table; no trigger, table OnModify, page OnModifyRecord.
// Facts: the changed row that is left is not written and no modify trigger runs for it. A second SetValue on the new row is written
// at OK.
//
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

codeunit 84306 "REP RqNav Log"
{
    SingleInstance = true;
    var
        T: Text;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
}

table 84354 "REP RqNav Row No"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 84355 "REP RqNav Row Code"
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('tM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
    end;
}

report 84325 "REP RqNav Req TN1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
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
            Other: Record "REP RqNav Row No" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84326 "REP RqNav Req TN3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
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
            Other: Record "REP RqNav Row No" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84327 "REP RqNav Req DN1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
        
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
            Other: Record "REP RqNav Row No";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84328 "REP RqNav Req DN3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
        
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
            Other: Record "REP RqNav Row No";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84329 "REP RqNav Req TC1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row Code";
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
            Other: Record "REP RqNav Row Code" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84330 "REP RqNav Req TC3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row Code";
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
            Other: Record "REP RqNav Row Code" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84331 "REP RqNav Req DC1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row Code";
        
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
            Other: Record "REP RqNav Row Code";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84332 "REP RqNav Req DC3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row Code";
        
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
            Other: Record "REP RqNav Row Code";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84333 "REP RqNav Req TP1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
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

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqNav Log";
        begin
            Log.Add('pM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqNav Row No" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84334 "REP RqNav Req TP3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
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

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqNav Log";
        begin
            Log.Add('pM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqNav Row No" temporary;
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84335 "REP RqNav Req DP1"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
        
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

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqNav Log";
        begin
            Log.Add('pM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqNav Row No";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

report 84336 "REP RqNav Req DP3"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqNav Row No";
        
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

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqNav Log";
        begin
            Log.Add('pM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqNav Row No";
            Log: Codeunit "REP RqNav Log";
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
        Log: Codeunit "REP RqNav Log";
    begin
        Log.Add('prereport');
    end;
}

codeunit 84307 "REP RqNav Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP RqNav Log";

    [Test]
    [HandlerFunctions('HN01')]
    procedure Temp_NoCode_Next_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN02')]
    procedure Temp_NoCode_Next_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN03')]
    procedure Temp_NoCode_Previous_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN04')]
    procedure Temp_NoCode_Previous_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN05')]
    procedure Temp_NoCode_First_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN06')]
    procedure Temp_NoCode_First_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN07')]
    procedure Temp_NoCode_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; set2; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_NoCode_NextThenEdit_OK');
    end;

    [Test]
    [HandlerFunctions('HN08')]
    procedure Db_NoCode_Next_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN09')]
    procedure Db_NoCode_Next_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN10')]
    procedure Db_NoCode_Previous_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN11')]
    procedure Db_NoCode_Previous_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN12')]
    procedure Db_NoCode_First_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN13')]
    procedure Db_NoCode_First_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN14')]
    procedure Db_NoCode_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DN1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; set2; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/other 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_NoCode_NextThenEdit_OK');
    end;

    [Test]
    [HandlerFunctions('HN15')]
    procedure Temp_OnModify_Next_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN16')]
    procedure Temp_OnModify_Next_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN17')]
    procedure Temp_OnModify_Previous_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN18')]
    procedure Temp_OnModify_Previous_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN19')]
    procedure Temp_OnModify_First_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN20')]
    procedure Temp_OnModify_First_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN21')]
    procedure Temp_OnModify_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; set2; tM 2 other was two; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModify_NextThenEdit_OK');
    end;

    [Test]
    [HandlerFunctions('HN22')]
    procedure Db_OnModify_Next_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN23')]
    procedure Db_OnModify_Next_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN24')]
    procedure Db_OnModify_Previous_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN25')]
    procedure Db_OnModify_Previous_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN26')]
    procedure Db_OnModify_First_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN27')]
    procedure Db_OnModify_First_Cancel()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN28')]
    procedure Db_OnModify_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row Code";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DC1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredCode());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; set2; tM 2 other was two; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/other 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModify_NextThenEdit_OK');
    end;

    [Test]
    [HandlerFunctions('HN29')]
    procedure Temp_OnModifyRecord_Next_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN30')]
    procedure Temp_OnModifyRecord_Next_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN31')]
    procedure Temp_OnModifyRecord_Previous_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN32')]
    procedure Temp_OnModifyRecord_Previous_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN33')]
    procedure Temp_OnModifyRecord_First_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN34')]
    procedure Temp_OnModifyRecord_First_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN35')]
    procedure Temp_OnModifyRecord_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req TP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; set2; pM 2 other was two; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Temp_OnModifyRecord_NextThenEdit_OK');
    end;

    [Test]
    [HandlerFunctions('HN36')]
    procedure Db_OnModifyRecord_Next_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_Next_OK');
    end;

    [Test]
    [HandlerFunctions('HN37')]
    procedure Db_OnModifyRecord_Next_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_Next_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN38')]
    procedure Db_OnModifyRecord_Previous_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_Previous_OK');
    end;

    [Test]
    [HandlerFunctions('HN39')]
    procedure Db_OnModifyRecord_Previous_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; qcp rec 2/two stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_Previous_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN40')]
    procedure Db_OnModifyRecord_First_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_First_OK');
    end;

    [Test]
    [HandlerFunctions('HN41')]
    procedure Db_OnModifyRecord_First_Cancel()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP3");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h three; set; nav true page one err=; stored after nav 1/one 2/two 3/three ; qcp rec 1/one stored 1/one 2/two 3/three ; invoked err=; back err= code=; db 1/one 2/two 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_First_Cancel');
    end;

    [Test]
    [HandlerFunctions('HN42')]
    procedure Db_OnModifyRecord_NextThenEdit_OK()
    var
        R: Record "REP RqNav Row No";
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        R.Id := 3; R.Name := 'three'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqNav Req DP1");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            Log.Add('db ' + StoredNo());
            Error('no-error');
        end;
        Assert.AreEqual('h one; set; nav true page two err=; stored after nav 1/one 2/two 3/three ; set2; pM 2 other was two; qcp rec 2/other stored 1/one 2/other 3/three ; invoked err=; prereport; back err= code=; db 1/one 2/other 3/three ; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'Db_OnModifyRecord_NextThenEdit_OK');
    end;

    [RequestPageHandler]
    procedure HN01(var P: TestRequestPage "REP RqNav Req TN1")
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
    procedure HN02(var P: TestRequestPage "REP RqNav Req TN1")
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
    procedure HN03(var P: TestRequestPage "REP RqNav Req TN3")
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
    procedure HN04(var P: TestRequestPage "REP RqNav Req TN3")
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
    procedure HN05(var P: TestRequestPage "REP RqNav Req TN3")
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
    procedure HN06(var P: TestRequestPage "REP RqNav Req TN3")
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
    procedure HN07(var P: TestRequestPage "REP RqNav Req TN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN08(var P: TestRequestPage "REP RqNav Req DN1")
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
    procedure HN09(var P: TestRequestPage "REP RqNav Req DN1")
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
    procedure HN10(var P: TestRequestPage "REP RqNav Req DN3")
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
    procedure HN11(var P: TestRequestPage "REP RqNav Req DN3")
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
    procedure HN12(var P: TestRequestPage "REP RqNav Req DN3")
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
    procedure HN13(var P: TestRequestPage "REP RqNav Req DN3")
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
    procedure HN14(var P: TestRequestPage "REP RqNav Req DN1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN15(var P: TestRequestPage "REP RqNav Req TC1")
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
    procedure HN16(var P: TestRequestPage "REP RqNav Req TC1")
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
    procedure HN17(var P: TestRequestPage "REP RqNav Req TC3")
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
    procedure HN18(var P: TestRequestPage "REP RqNav Req TC3")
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
    procedure HN19(var P: TestRequestPage "REP RqNav Req TC3")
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
    procedure HN20(var P: TestRequestPage "REP RqNav Req TC3")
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
    procedure HN21(var P: TestRequestPage "REP RqNav Req TC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN22(var P: TestRequestPage "REP RqNav Req DC1")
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
    procedure HN23(var P: TestRequestPage "REP RqNav Req DC1")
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
    procedure HN24(var P: TestRequestPage "REP RqNav Req DC3")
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
    procedure HN25(var P: TestRequestPage "REP RqNav Req DC3")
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
    procedure HN26(var P: TestRequestPage "REP RqNav Req DC3")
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
    procedure HN27(var P: TestRequestPage "REP RqNav Req DC3")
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

    [RequestPageHandler]
    procedure HN28(var P: TestRequestPage "REP RqNav Req DC1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredCode());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN29(var P: TestRequestPage "REP RqNav Req TP1")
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
    procedure HN30(var P: TestRequestPage "REP RqNav Req TP1")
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
    procedure HN31(var P: TestRequestPage "REP RqNav Req TP3")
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
    procedure HN32(var P: TestRequestPage "REP RqNav Req TP3")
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
    procedure HN33(var P: TestRequestPage "REP RqNav Req TP3")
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
    procedure HN34(var P: TestRequestPage "REP RqNav Req TP3")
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
    procedure HN35(var P: TestRequestPage "REP RqNav Req TP1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HN36(var P: TestRequestPage "REP RqNav Req DP1")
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
    procedure HN37(var P: TestRequestPage "REP RqNav Req DP1")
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
    procedure HN38(var P: TestRequestPage "REP RqNav Req DP3")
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
    procedure HN39(var P: TestRequestPage "REP RqNav Req DP3")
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
    procedure HN40(var P: TestRequestPage "REP RqNav Req DP3")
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
    procedure HN41(var P: TestRequestPage "REP RqNav Req DP3")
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
    procedure HN42(var P: TestRequestPage "REP RqNav Req DP1")
    begin
        Log.Add('h ' + P.NameCtl.Value());
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        ClearLastError();
        Log.Add('nav ' + Format(P.Next(), 0, 9) + ' page ' + P.NameCtl.Value() + ' err=' + GetLastErrorText());
        Log.Add('stored after nav ' + StoredNo());
        P.NameCtl.SetValue('other');
        Log.Add('set2');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    local procedure StoredNo() S: Text
    var
        R: Record "REP RqNav Row No";
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id) + '/' + R.Name + ' ';
            until R.Next() = 0;
    end;
    local procedure StoredCode() S: Text
    var
        R: Record "REP RqNav Row Code";
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id) + '/' + R.Name + ' ';
            until R.Next() = 0;
    end;
}
