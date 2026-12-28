// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: OwnProcedurePageMethodPlacesCommon.al
// Three and five own procedures of the name, in page code and page extension code: with an overload without parameters
// among them ("P"), and where every overload takes parameters ("N"). A cell is `number=log[error]`: `[]` means BC ran
// the platform method. Cells: 1 SaveRecord(), 3 Update(), 5 Update(false). Measured on BC 28.5.
codeunit 65711 "OPM3 Log"
{
    SingleInstance = true;

    var
        T: Text;
        W: Integer;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := T;
        T := '';
        exit(R);
    end;

    procedure SetWhich(N: Integer)
    begin
        W := N;
    end;

    procedure Which(): Integer
    begin
        exit(W);
    end;
}

page 65710 "OPM3 P3"
{
    PageType = Card;
    SourceTable = "OPM2 Row";

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord() begin Log.Add('own'); end;
    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure Update() begin Log.Add('own'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
}

page 65711 "OPM3 P5"
{
    PageType = Card;
    SourceTable = "OPM2 Row";

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord() begin Log.Add('own'); end;
    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure SaveRecord(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure Update() begin Log.Add('own'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(T: Text; U: Text) begin Log.Add('own5'); end;
}

page 65712 "OPM3 N3"
{
    PageType = Card;
    SourceTable = "OPM2 Row";

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
}

page 65713 "OPM3 N5"
{
    PageType = Card;
    SourceTable = "OPM2 Row";

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure SaveRecord(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure SaveRecord(I: Integer; T: Text) begin Log.Add('own6'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure Update(I: Integer; T: Text) begin Log.Add('own6'); end;
}

page 65714 "OPM3 XP3" { PageType = Card; SourceTable = "OPM2 Row"; }
page 65715 "OPM3 XP5" { PageType = Card; SourceTable = "OPM2 Row"; }
page 65716 "OPM3 XN3" { PageType = Card; SourceTable = "OPM2 Row"; }
page 65717 "OPM3 XN5" { PageType = Card; SourceTable = "OPM2 Row"; }

pageextension 65710 "OPM3 XP3 Ext" extends "OPM3 XP3"
{
    actions
    {
        addlast(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord() begin Log.Add('own'); end;
    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure Update() begin Log.Add('own'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
}

pageextension 65711 "OPM3 XP5 Ext" extends "OPM3 XP5"
{
    actions
    {
        addlast(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord() begin Log.Add('own'); end;
    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure SaveRecord(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure Update() begin Log.Add('own'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(T: Text; U: Text) begin Log.Add('own5'); end;
}

pageextension 65712 "OPM3 XN3 Ext" extends "OPM3 XN3"
{
    actions
    {
        addlast(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
}

pageextension 65713 "OPM3 XN5 Ext" extends "OPM3 XN5"
{
    actions
    {
        addlast(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Log.Which() of
                        1: CurrPage.SaveRecord();
                        3: CurrPage.Update();
                        5: CurrPage.Update(false);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM3 Log";

    local procedure SaveRecord(I: Integer) begin Log.Add('own2'); end;
    local procedure SaveRecord(T: Text) begin Log.Add('own3'); end;
    local procedure SaveRecord(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure SaveRecord(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure SaveRecord(I: Integer; T: Text) begin Log.Add('own6'); end;
    local procedure Update(I: Integer) begin Log.Add('own2'); end;
    local procedure Update(T: Text) begin Log.Add('own3'); end;
    local procedure Update(I: Integer; J: Integer) begin Log.Add('own4'); end;
    local procedure Update(T: Text; U: Text) begin Log.Add('own5'); end;
    local procedure Update(I: Integer; T: Text) begin Log.Add('own6'); end;
}

codeunit 65710 "OPM3 Own Method Count Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "OPM3 Log";

    local procedure RunOne(Page_: Integer)
    var
        P1: TestPage "OPM3 P3";
        P2: TestPage "OPM3 P5";
        P3: TestPage "OPM3 N3";
        P4: TestPage "OPM3 N5";
        P5: TestPage "OPM3 XP3";
        P6: TestPage "OPM3 XP5";
        P7: TestPage "OPM3 XN3";
        P8: TestPage "OPM3 XN5";
    begin
        case Page_ of
            1: begin P1.OpenView(); P1.Go.Invoke(); end;
            2: begin P2.OpenView(); P2.Go.Invoke(); end;
            3: begin P3.OpenView(); P3.Go.Invoke(); end;
            4: begin P4.OpenView(); P4.Go.Invoke(); end;
            5: begin P5.OpenView(); P5.Go.Invoke(); end;
            6: begin P6.OpenView(); P6.Go.Invoke(); end;
            7: begin P7.OpenView(); P7.Go.Invoke(); end;
            8: begin P8.OpenView(); P8.Go.Invoke(); end;
        end;
    end;

    local procedure Check(Page_: Integer)
    var
        N: Integer;
        L: Text;
        E: Text;
        Got: Text;
    begin
        for N := 1 to 5 do
            if N in [1, 3, 5] then begin
                Log.Take();
                Log.SetWhich(N);
                ClearLastError();
                asserterror
                begin
                    RunOne(Page_);
                    Error('ran');
                end;
                L := Log.Take();
                E := GetLastErrorText();
                if E = 'ran' then
                    E := '';
                Got += StrSubstNo('%1=%2[%3] ', N, L, CopyStr(E, 1, 45));
            end;
        if Got <> '1=[] 3=[] 5=[] ' then
            Error('%1', Got);
    end;

    [Test]
    procedure PageThree() begin Check(1); end;
    [Test]
    procedure PageFive() begin Check(2); end;
    [Test]
    procedure PageThreeNoParameterless() begin Check(3); end;
    [Test]
    procedure PageFiveNoParameterless() begin Check(4); end;
    [Test]
    procedure ExtensionThree() begin Check(5); end;
    [Test]
    procedure ExtensionFive() begin Check(6); end;
    [Test]
    procedure ExtensionThreeNoParameterless() begin Check(7); end;
    [Test]
    procedure ExtensionFiveNoParameterless() begin Check(8); end;
}
