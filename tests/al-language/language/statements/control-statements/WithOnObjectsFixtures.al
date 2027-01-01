// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures for WithOnObjectsMemberNames.al (codeunit 86031) and WithOnObjectsEvaluation.al (codeunit 86032).
// "WOBLog" is used by codeunit 86032 only (and by the report's OnPreReport, which only 86032 runs).
table 86000 "WOBRow"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    procedure GetNum(): Integer
    begin
        exit(700);
    end;
}

report 86000 "WOBReport"
{
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        Log: Codeunit "WOBLog";
    begin
        Log.Add('ran' + Format(Num));
    end;

    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure LocalName(): Text
    begin
        exit('subject');
    end;

    procedure ProcName(): Text
    begin
        exit('subject');
    end;
}

page 86018 "WOBPage"
{
    PageType = Card;
    SourceTable = "WOBRow";
    Caption = 'PageCap';

    layout
    {
        area(Content)
        {
            field(NameCtl; Rec.Name)
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure LocalName(): Text
    begin
        exit('subject');
    end;

    procedure ProcName(): Text
    begin
        exit('subject');
    end;
}

query 86000 "WOBQuery"
{
    elements
    {
        dataitem(R; "WOBRow")
        {
            column(NoCol; "No.") { }
            filter(NameFilter; Name) { }
        }
    }
}

xmlport 86000 "WOBPort"
{
    Format = VariableText;

    schema
    {
        textelement(root)
        {
            tableelement(R; "WOBRow")
            {
                fieldelement(no; R."No.") { }
            }
        }
    }

    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure ProcName(): Text
    begin
        exit('subject');
    end;
}

codeunit 86001 "WOBLog"
{
    SingleInstance = true;

    var
        Txt: Text;
        N: Integer;

    procedure Reset()
    begin
        Txt := '';
        N := 0;
    end;

    procedure Add(T: Text)
    begin
        Txt += T + ';';
    end;

    procedure Next(): Integer
    begin
        N += 1;
        exit(N);
    end;

    procedure Get(): Text
    begin
        exit(Txt);
    end;
}

codeunit 86010 "WOBSub"
{
    var
        Num: Integer;

    trigger OnRun()
    begin
        Num += 100;
    end;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure LocalName(): Text
    begin
        exit('subject');
    end;

    procedure ParamName(): Text
    begin
        exit('subject');
    end;

    procedure GlobalName(): Text
    begin
        exit('subject');
    end;

    procedure ProcName(): Text
    begin
        exit('subject');
    end;

    procedure Abs(V: Integer): Integer
    begin
        exit(999);
    end;

    procedure OnlySub(): Text
    begin
        exit('onlysub' + Format(Num));
    end;
}

codeunit 86011 "WOBSub2"
{
    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num + 1000);
    end;

    procedure Only2(): Text
    begin
        exit('only2');
    end;
}

interface "WOBIFace"
{
    procedure SetNum(V: Integer);
    procedure GetNum(): Integer;
}

codeunit 86014 "WOBImplA" implements "WOBIFace"
{
    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;
}

codeunit 86029 "WOBImplB" implements "WOBIFace"
{
    var
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V + 5000;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;
}
