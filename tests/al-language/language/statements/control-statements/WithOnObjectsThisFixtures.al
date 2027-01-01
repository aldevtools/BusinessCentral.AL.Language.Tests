// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures for WithOnObjectsThis.al (codeunit 86113) and WithOnObjectsElements.al (codeunit 86114).
codeunit 86110 "WOBThisOuter"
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

    procedure SubOnly(): Text
    begin
        exit('subonly');
    end;

    procedure Hidden(): Text
    begin
        exit('outer');
    end;

    procedure Held(): Text
    begin
        exit('outer');
    end;

    procedure Intern(): Text
    begin
        exit('outer');
    end;
}

codeunit 86111 "WOBThisSelf"
{
    var
        Num: Integer;
        Other: Text;
        Held: Text;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num + 500);
    end;

    procedure GProc(): Text
    begin
        exit('gproc');
    end;

    local procedure LProc(): Text
    begin
        exit('lproc');
    end;

    local procedure Hidden(): Text
    begin
        exit('this');
    end;

    internal procedure Intern(): Text
    begin
        exit('this');
    end;

    procedure GlobalVariable(): Text
    begin
        Num := 0;
        with this do
            Num := 5;
        exit(Format(Num));
    end;

    procedure GlobalProcedure(): Text
    var
        R: Text;
    begin
        with this do
            R := GProc();
        exit(R);
    end;

    procedure LocalProcedure(): Text
    var
        R: Text;
    begin
        with this do
            R := LProc();
        exit(R);
    end;

    procedure LocalVsGlobalVariable(): Text
    var
        Num: Integer;
        Seen: Integer;
    begin
        this.Num := 100;
        Num := 1;
        with this do begin
            Seen := Num;
            Num := 7;
        end;
        exit(Format(Seen) + '/' + Format(Num) + '/' + Format(this.Num));
    end;

    procedure ParameterVsGlobalVariable(): Text
    begin
        this.Num := 100;
        exit(ParameterCase(1));
    end;

    local procedure ParameterCase(Num: Integer): Text
    var
        Seen: Integer;
    begin
        with this do begin
            Seen := Num;
            Num := 7;
        end;
        exit(Format(Seen) + '/' + Format(Num) + '/' + Format(this.Num));
    end;

    procedure LocalVsGlobalProcedure(): Text
    var
        GProc: Text;
        R: Text;
    begin
        GProc := 'local';
        with this do
            R := GProc;
        with this do
            R += '/' + GProc();
        exit(R);
    end;

    procedure LocalVsLocalProcedure(): Text
    var
        LProc: Text;
        R: Text;
    begin
        LProc := 'local';
        with this do
            R := LProc;
        with this do
            R += '/' + LProc();
        exit(R);
    end;

    procedure LocalVsInternalProcedure(): Text
    var
        Intern: Text;
        R: Text;
    begin
        Intern := 'local';
        with this do
            R := Intern;
        exit(R);
    end;

    procedure NamesThisLacks(): Text
    var
        Mine: Text;
    begin
        with this do begin
            Mine := 'mine';
            Other := 'global';
        end;
        exit(Mine + '/' + Other);
    end;

    procedure ThisInsideOuter(): Text
    var
        O: Codeunit "WOBThisOuter";
        R: Text;
    begin
        Num := 1;
        O.SetNum(2);
        with O do
            with this do
                R := Format(GetNum()) + '/' + SubOnly();
        exit(R);
    end;

    procedure OuterInsideThis(): Text
    var
        O: Codeunit "WOBThisOuter";
        R: Text;
    begin
        Num := 1;
        O.SetNum(2);
        with this do
            with O do
                R := Format(GetNum()) + '/' + GProc();
        exit(R);
    end;

    procedure OuterVsThisLocalProcedure(): Text
    var
        O: Codeunit "WOBThisOuter";
        R: Text;
    begin
        with O do
            with this do
                R := Hidden();
        exit(R);
    end;

    procedure OuterVsThisGlobalVariable(): Text
    var
        O: Codeunit "WOBThisOuter";
        R: Text;
    begin
        Held := 'this';
        with O do
            with this do
                R := Held;
        exit(R);
    end;

    procedure OuterVsThisInternalProcedure(): Text
    var
        O: Codeunit "WOBThisOuter";
        R: Text;
    begin
        with O do
            with this do
                R := Intern();
        exit(R);
    end;
}

table 86110 "WOBThisRow"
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

    procedure ThisField(): Text
    var
        Name: Text;
    begin
        Name := 'local';
        with this do
            Name := 'member';
        exit(Name + '/' + Rec.Name);
    end;
}

page 86110 "WOBThisPage"
{
    layout
    {
        area(Content)
        {
            field(NameCtl; NameVar)
            {
                ApplicationArea = All;
                ToolTip = 'Name';
            }
        }
    }

    var
        NameVar: Text;
        Num: Integer;

    procedure SetNum(V: Integer)
    begin
        Num := V;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    procedure PageThis(): Text
    var
        Num: Integer;
        Caption: Text;
    begin
        this.Num := 100;
        Num := 1;
        Caption := 'local';
        with this do begin
            Num := 7;
            Caption := 'member';
        end;
        exit(Format(Num) + '/' + Format(this.Num) + '/' + Caption + '/' + CurrPage.Caption());
    end;
}

report 86110 "WOBThisReport"
{
    ProcessingOnly = true;

    var
        Num: Integer;

    procedure ReportThis(): Text
    var
        Num: Integer;
    begin
        this.Num := 100;
        Num := 1;
        with this do
            Num := 7;
        exit(Format(Num) + '/' + Format(this.Num));
    end;
}

xmlport 86110 "WOBThisPort"
{
    schema
    {
        textelement(Root) { }
    }

    var
        Num: Integer;

    procedure PortThis(): Text
    var
        Num: Integer;
    begin
        this.Num := 100;
        Num := 1;
        with this do
            Num := 7;
        exit(Format(Num) + '/' + Format(this.Num));
    end;
}

interface "WOBElem"
{
    procedure SetNum(V: Integer);
    procedure GetNum(): Integer;
}

codeunit 86112 "WOBElemImpl" implements "WOBElem"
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
