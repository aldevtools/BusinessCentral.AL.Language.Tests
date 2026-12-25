// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// The request page of a report with a source table: more kinds of errors in the code of the row save (ErrorInfo, Error(''),
// TestField, FieldError, a failed Get, a duplicate Insert, a division by zero), what that error rolls back, a row changed by
// code only or changed and set back, and ModifyAllowed = false. OK and Cancel, temporary and database row.
// Facts: with no open write transaction before Report.Run, the error is not raised to the caller and GetLastErrorText holds it.
// The other case is Db_ErrorInOnModify_Uncommitted_OK in RequestPageRowSaveValues.al.
// With Error('') and OK the save code runs twice and
// Invoke() returns before OnQueryClosePage; with Cancel it runs once. A row that OnOpenPage wrote stays after the error, a row
// that the save code wrote does not. A change by code is saved like a typed one. When OnValidate puts the old value back, the save
// code still runs. With ModifyAllowed = false the last error is "Page cannot be saved.", code SaveAbort, and nothing is raised.
//
// Fixtures used: none; all objects are in this file.
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger and request page shapes are under test, and the tests commit

table 84363 "REP RqKnd Oth"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 84313 "REP RqKnd Log"
{
    SingleInstance = true;
    var
        T: Text;
        Kind: Text;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
    procedure Arm(K: Text) begin Kind := K; end;
    procedure Fire()
    var
        Oth: Record "REP RqKnd Oth";
        Zero: Integer;
    begin
        if Kind = '' then
            exit;
        Add('fire');
        case Kind of
            'dlg': Error('boom');
            'ei': Error(ErrorInfo.Create('boom info'));
            'empty': Error('');
            'tf': begin Oth.Id := 40; Oth.TestField(Name); end;
            'fe': begin Oth.Id := 41; Oth.FieldError(Name, 'is bad'); end;
            'get': Oth.Get(99);
            'dup': begin Oth.Id := 50; Oth.Insert(); Oth.Insert(); end;
            'div': Zero := 1 div Zero;
        end;
        Add('after fire');
    end;
    procedure Rows() S: Text
    var
        Oth: Record "REP RqKnd Oth";
    begin
        if Oth.FindSet() then
            repeat
                S += Format(Oth.Id) + ' ';
            until Oth.Next() = 0;
    end;
}

table 84364 "REP RqKnd Row No"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                if Rec.Name = 'undo' then
                    Rec.Name := xRec.Name;
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 84365 "REP RqKnd Row Code"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            begin
                if Rec.Name = 'undo' then
                    Rec.Name := xRec.Name;
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnModify()
    var
        Oth: Record "REP RqKnd Oth";
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('tM ' + Rec.Name + ' was ' + xRec.Name);
        Oth.Id := 9; if Oth.Insert() then;
        Log.Fire();
    end;
}

report 84344 "REP RqKnd Req DC"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row Code";
        
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row Code";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84345 "REP RqKnd Req TC"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row Code";
        SourceTableTemporary = true;
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row Code" temporary;
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84346 "REP RqKnd Req DP"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Log.Fire();
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84347 "REP RqKnd Req TP"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        SourceTableTemporary = true;
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Log.Fire();
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No" temporary;
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84348 "REP RqKnd Req DW"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row Code";
        
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1); Oth.Id := 8; Oth.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row Code";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84349 "REP RqKnd Req DV"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('pM ' + Rec.Name);
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84351 "REP RqKnd Req TV"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        SourceTableTemporary = true;
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('pM ' + Rec.Name);
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No" temporary;
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84352 "REP RqKnd Req DL"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        
        ModifyAllowed = false;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

report 84353 "REP RqKnd Req DN"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqKnd Row No";
        
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := V;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        var
            Oth: Record "REP RqKnd Oth";
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqKnd Row No";
            Log: Codeunit "REP RqKnd Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Rec.Name + ' xrec ' + xRec.Name + ' stored ' + S + 'oth ' + Log.Rows());
            exit(true);
        end;
        trigger OnClosePage()
        var
            Log: Codeunit "REP RqKnd Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqKnd Log";
    begin
        Log.Add('prereport oth ' + Log.Rows());
    end;

    var
        V: Text[30];
}

codeunit 84314 "REP RqKnd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP RqKnd Log";

    [Test]
    [HandlerFunctions('HK01')]
    procedure TableOnModify_Db_TestField_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; prereport oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_TestField_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK02')]
    procedure TableOnModify_Db_EmptyError_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; tM typed was one; fire; invoked err= code=Dialog oth ; qcp rec typed xrec typed stored 1/one oth ; ocp typed; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_EmptyError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK03')]
    procedure TableOnModify_Db_ErrorInfo_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=boom info code=Dialog oth ; prereport oth ; back err=boom info oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_ErrorInfo_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK04')]
    procedure TableOnModify_Db_FieldError_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Name is bad in REP RqKnd Oth Id=''41''. code=NCLCSRTS:TableErrorStr oth ; prereport oth ; back err=Name is bad in REP RqKnd Oth Id=''41''. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_FieldError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK05')]
    procedure TableOnModify_Db_FailedGet_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=The REP RqKnd Oth does not exist. Identification fields and values: Id=''99'' code=DB:RecordNotFound oth ; prereport oth ; back err=The REP RqKnd Oth does not exist. Identification fields and values: Id=''99'' oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_FailedGet_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK06')]
    procedure TableOnModify_Db_DuplicateInsert_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; after fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=The record in table REP RqKnd Oth already exists. Identification fields and values: Id=''50'' code=DB:RecordExists oth ; prereport oth ; back err=The record in table REP RqKnd Oth already exists. Identification fields and values: Id=''50'' oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_DuplicateInsert_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK07')]
    procedure TableOnModify_Db_DivideByZero_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Attempted to divide by zero. code=AL:DivideByZero oth ; prereport oth ; back err=Attempted to divide by zero. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_DivideByZero_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK08')]
    procedure TableOnModify_Db_TestField_Typed_Cancel()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_TestField_Typed_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK09')]
    procedure TableOnModify_Db_TestField_TypedBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; fire; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; prereport oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_TestField_TypedBack_OK');
    end;

    [Test]
    [HandlerFunctions('HK10')]
    procedure TableOnModify_Temp_TestField_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; prereport oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_TestField_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK11')]
    procedure OnModifyRecord_Db_TestField_Typed_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM typed; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; prereport oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Db_TestField_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK12')]
    procedure OnModifyRecord_Temp_TestField_Typed_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM typed; fire; qcp rec typed xrec typed stored 1/one oth ; ocp typed; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; prereport oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Temp_TestField_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK13')]
    procedure OnModifyRecord_Db_TestField_TypedBack_Cancel()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM one; fire; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. code=TestField oth ; back err=Name must have a value in REP RqKnd Oth: Id=40. It cannot be zero or empty. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Db_TestField_TypedBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK14')]
    procedure TableOnModify_Db_EmptyError_Typed_Cancel()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err= code=Dialog oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_EmptyError_Typed_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK15')]
    procedure TableOnModify_Db_EmptyError_TypedBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; fire; tM one was one; fire; invoked err= code=Dialog oth ; qcp rec one xrec one stored 1/one oth ; ocp one; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_EmptyError_TypedBack_OK');
    end;

    [Test]
    [HandlerFunctions('HK16')]
    procedure TableOnModify_Temp_EmptyError_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; tM typed was one; fire; invoked err= code=Dialog oth ; qcp rec typed xrec typed stored 1/one oth ; ocp typed; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_EmptyError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK17')]
    procedure OnModifyRecord_Db_EmptyError_Typed_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM typed; fire; pM typed; fire; invoked err= code=Dialog oth ; qcp rec typed xrec typed stored 1/one oth ; ocp typed; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Db_EmptyError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK18')]
    procedure OnModifyRecord_Temp_EmptyError_Typed_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM typed; fire; pM typed; fire; invoked err= code=Dialog oth ; qcp rec typed xrec typed stored 1/one oth ; ocp typed; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Temp_EmptyError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK19')]
    procedure OnModifyRecord_Db_EmptyError_TypedBack_Cancel()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DP");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM one; fire; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err= code=Dialog oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecord_Db_EmptyError_TypedBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK20')]
    procedure OpenPageWritesRow_ErrorText_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DW");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; fire; qcp rec typed xrec typed stored 1/one oth 8 ; ocp typed; invoked err=boom code=Dialog oth 8 ; prereport oth 8 ; back err=boom oth 8 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OpenPageWritesRow_ErrorText_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK21')]
    procedure OpenPageWritesRow_NoError_Typed_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DW");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM typed was one; qcp rec typed xrec typed stored 1/typed oth 8 9 ; ocp typed; invoked err= code= oth 8 9 ; prereport oth 8 9 ; back err= oth 8 9 ; row1 typed; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OpenPageWritesRow_NoError_Typed_OK');
    end;

    [Test]
    [HandlerFunctions('HK27')]
    procedure TableOnModify_Temp_NoError_CodeThenCodeBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_NoError_CodeThenCodeBack_OK');
    end;

    [Test]
    [HandlerFunctions('HK28')]
    procedure TableOnModify_Db_NoError_CodeThenCodeBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_CodeThenCodeBack_OK');
    end;

    [Test]
    [HandlerFunctions('HK29')]
    procedure TableOnModify_Temp_NoError_ByCode_Cancel()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM code was one; qcp rec code xrec code stored 1/code oth 9 ; ocp code; invoked err= code= oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_NoError_ByCode_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK30')]
    procedure TableOnModify_Db_NoError_ByCode_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM code was one; qcp rec code xrec code stored 1/code oth 9 ; ocp code; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 code; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_ByCode_OK');
    end;

    [Test]
    [HandlerFunctions('HK31')]
    procedure TableOnModify_Db_NoError_ByCode_Cancel()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM code was one; qcp rec code xrec code stored 1/code oth 9 ; ocp code; invoked err= code= oth 9 ; back err= oth 9 ; row1 code; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_ByCode_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK32')]
    procedure OnModifyRecordFalse_Db_NoError_ByCode_Cancel()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DV");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM code; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err= code= oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecordFalse_Db_NoError_ByCode_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK33')]
    procedure OnModifyRecordFalse_Temp_NoError_ByCode_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TV");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; pM code; qcp rec code xrec code stored 1/one oth ; ocp code; invoked err= code= oth ; prereport oth ; back err= oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'OnModifyRecordFalse_Temp_NoError_ByCode_OK');
    end;

    [Test]
    [HandlerFunctions('HK34')]
    procedure ModifyNotAllowed_Db_NoError_ByCode_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DL");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; qcp rec code xrec code stored 1/one oth ; ocp code; invoked err=Page cannot be saved. code=SaveAbort oth ; prereport oth ; back err=Page cannot be saved. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'ModifyNotAllowed_Db_NoError_ByCode_OK');
    end;

    [Test]
    [HandlerFunctions('HK35')]
    procedure ModifyNotAllowed_Db_NoError_ByCode_Cancel()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DL");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; qcp rec one xrec one stored 1/one oth ; ocp one; invoked err=Page cannot be saved. code=SaveAbort oth ; back err=Page cannot be saved. oth ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'ModifyNotAllowed_Db_NoError_ByCode_Cancel');
    end;

    [Test]
    [HandlerFunctions('HK36')]
    procedure NoModifyCode_Db_NoError_ByCode_OK()
    var
        R: Record "REP RqKnd Row No";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DN");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; qcp rec code xrec code stored 1/code oth ; ocp code; invoked err= code= oth ; prereport oth ; back err= oth ; row1 code; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'NoModifyCode_Db_NoError_ByCode_OK');
    end;

    [Test]
    [HandlerFunctions('HK37')]
    procedure TableOnModify_Temp_NoError_ValidateRestores_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Temp_NoError_ValidateRestores_OK');
    end;

    [Test]
    [HandlerFunctions('HK38')]
    procedure TableOnModify_Db_NoError_ValidateRestores_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_ValidateRestores_OK');
    end;

    [Test]
    [HandlerFunctions('HK39')]
    procedure TableOnModify_Db_NoError_TypedThenCodeBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_TypedThenCodeBack_OK');
    end;

    [Test]
    [HandlerFunctions('HK40')]
    procedure TableOnModify_Db_NoError_CodeThenTypedBack_OK()
    var
        R: Record "REP RqKnd Row Code";
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Oth.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqKnd Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' oth ' + Log.Rows());
            R.Get(1);
            Log.Add('row1 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        Assert.AreEqual('h; set; tM one was one; qcp rec one xrec one stored 1/one oth 9 ; ocp one; invoked err= code= oth 9 ; prereport oth 9 ; back err= oth 9 ; row1 one; last=no-error', Log.Take() + 'last=' + GetLastErrorText(), 'TableOnModify_Db_NoError_CodeThenTypedBack_OK');
    end;

    [RequestPageHandler]
    procedure HK01(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK02(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK03(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('ei');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK04(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('fe');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK05(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('get');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK06(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('dup');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK07(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('div');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK08(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK09(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK10(var P: TestRequestPage "REP RqKnd Req TC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK11(var P: TestRequestPage "REP RqKnd Req DP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK12(var P: TestRequestPage "REP RqKnd Req TP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK13(var P: TestRequestPage "REP RqKnd Req DP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('tf');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK14(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK15(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK16(var P: TestRequestPage "REP RqKnd Req TC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK17(var P: TestRequestPage "REP RqKnd Req DP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK18(var P: TestRequestPage "REP RqKnd Req TP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK19(var P: TestRequestPage "REP RqKnd Req DP")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('empty');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK20(var P: TestRequestPage "REP RqKnd Req DW")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('dlg');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK21(var P: TestRequestPage "REP RqKnd Req DW")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK27(var P: TestRequestPage "REP RqKnd Req TC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        P.VarCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK28(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        P.VarCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK29(var P: TestRequestPage "REP RqKnd Req TC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK30(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK31(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK32(var P: TestRequestPage "REP RqKnd Req DV")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK33(var P: TestRequestPage "REP RqKnd Req TV")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK34(var P: TestRequestPage "REP RqKnd Req DL")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK35(var P: TestRequestPage "REP RqKnd Req DL")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK36(var P: TestRequestPage "REP RqKnd Req DN")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK37(var P: TestRequestPage "REP RqKnd Req TC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('undo');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK38(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('undo');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK39(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.VarCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;

    [RequestPageHandler]
    procedure HK40(var P: TestRequestPage "REP RqKnd Req DC")
    var
        Oth: Record "REP RqKnd Oth";
    begin
        Log.Add('h');
        P.VarCtl.SetValue('code');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' oth ' + Log.Rows());
    end;
}
