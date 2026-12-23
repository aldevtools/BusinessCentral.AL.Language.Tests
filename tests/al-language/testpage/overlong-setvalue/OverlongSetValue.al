// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own tables 85123 and 85124, pages 85123 - 85136, extensions 85123, codeunits 85123 - 85129 and 85153)
// Probe: al-runner issue 11383: WHEN Business Central checks the length of a text typed into a TestPage control of a Text[10] or
//   Code[10] field: at SetValue, or only when the row is saved. Written against BC 28.5; 27 and 29 by the corpus CI.
//
// Facts:
//   - At SetValue (TestValidation, the value does not stay, nothing is saved) when something validates the entry: an OnValidate of the
//     table field or of the control, a modify() trigger of a table or page extension, a subscriber to a table or page validate event
//     (also a manual subscriber that is NOT bound), a TableRelation of the field or the control (also with
//     ValidateTableRelation = false), a variable or a global record field behind the control, and the Numeric and CharAllowed checks
//     for their own characters.
//   - Otherwise SetValue succeeds and Value() reads the typed text (Code: upper case). NotBlank, MultiLine, OnAssistEdit, OnLookup,
//     OnDrillDown, ExtendedDatatype, a page OnModifyRecord and a part linked to the field do not change that. The error is then an
//     error of the save: Close raises it as TestWrapped, a second Close runs nothing; Next, Previous, GoToKey and GoToRecord answer No and stay;
//     First and Last on a Card answer Yes, First on a List answers No; an action raises nothing and does not run; New() raises nothing.
//     OnValidate on ANOTHER control raises the length error at that SetValue.
//
// Each test asserts one string: set=ok or the error of SetValue, v = what the control reads after it, the step, the row as
// db='<field>'/<row count>, how Close ended, the trigger log. Shortened in the strings: VE: = "Validation error for Field: ",
// M= = ",  Message = ", LEN:12<=10 v=X = "The length of the string is 12, but it must be less than or equal to 10 characters. Value: X",
// (R) = " (Select Refresh to discard errors)".

table 85123 "LT OVL Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Plain; Text[10]) {}
        field(3; TabTrig; Text[10]) {
            trigger OnValidate()
            var Log: Codeunit "LT OVL Log";
            begin
                Log.Add('T');
            end;
        }
        field(4; PagTrig; Text[10]) {}
        field(5; ExtTab; Text[10]) {}
        field(6; ExtTabA; Text[10]) {}
        field(7; ExtPag; Text[10]) {}
        field(8; ExtPagA; Text[10]) {}
        field(9; SubTB; Text[10]) {}
        field(10; SubTA; Text[10]) {}
        field(11; SubPB; Text[10]) {}
        field(12; SubPA; Text[10]) {}
        field(13; ManT; Text[10]) {}
        field(14; ManP; Text[10]) {}
        field(15; Rel; Code[10]) { TableRelation = "LT OVL Master"; }
        field(16; RelNV; Code[10]) { TableRelation = "LT OVL Master"; ValidateTableRelation = false; }
        field(17; RelPg; Code[10]) {}
        field(18; NotBl; Text[10]) { NotBlank = true; }
        field(19; Numr; Text[10]) { Numeric = true; }
        field(20; ChAl; Text[10]) { CharAllowed = 'AZ'; }
        field(21; PgNum; Text[10]) {}
        field(22; PgChAl; Text[10]) {}
        field(23; PgNotBl; Text[10]) {}
        field(24; Multi; Text[10]) {}
        field(25; Assist; Text[10]) {}
        field(26; Look; Text[10]) {}
        field(27; Drill; Text[10]) {}
        field(28; Mail; Text[10]) { ExtendedDatatype = EMail; }
        field(29; LinkFld; Code[10]) {}
        field(30; CodeF; Code[10]) {}
        field(31; CodeT; Code[10]) {
            trigger OnValidate()
            var Log: Codeunit "LT OVL Log";
            begin
                Log.Add('CT');
            end;
        }
        field(32; Other; Text[10]) {}
        field(33; TLook; Text[10]) { trigger OnLookup() begin end; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 85124 "LT OVL Master"
{
    fields { field(1; "No."; Code[20]) { } field(2; Note; Text[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 85123 "LT OVL Log"
{
    SingleInstance = true;
    var Entries: Text;
    procedure Clear() begin Entries := ''; end;
    procedure Add(E: Text) begin Entries += E + ' '; end;
    procedure Dump(): Text begin exit(Entries); end;
}

tableextension 85123 "LT OVL Row Ext" extends "LT OVL Row"
{
    fields
    {
        modify(ExtTab)
        {
            trigger OnBeforeValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('XTB'); end;
        }
        modify(ExtTabA)
        {
            trigger OnAfterValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('XTA'); end;
        }
        field(100; ExtNew; Text[10]) { }
    }
}

codeunit 85124 "LT OVL Sub TB"
{
    [EventSubscriber(ObjectType::Table, Database::"LT OVL Row", 'OnBeforeValidateEvent', 'SubTB', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('STB');
    end;
}

codeunit 85125 "LT OVL Sub TA"
{
    [EventSubscriber(ObjectType::Table, Database::"LT OVL Row", 'OnAfterValidateEvent', 'SubTA', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('STA');
    end;
}

codeunit 85126 "LT OVL Sub PB"
{
    [EventSubscriber(ObjectType::Page, Page::"LT OVL Card", 'OnBeforeValidateEvent', 'SubPB', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('SPB');
    end;
}

codeunit 85127 "LT OVL Sub PA"
{
    [EventSubscriber(ObjectType::Page, Page::"LT OVL Card", 'OnAfterValidateEvent', 'SubPA', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('SPA');
    end;
}

codeunit 85128 "LT OVL Sub ManT"
{
    EventSubscriberInstance = Manual;
    [EventSubscriber(ObjectType::Table, Database::"LT OVL Row", 'OnBeforeValidateEvent', 'ManT', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('SMT');
    end;
}

codeunit 85129 "LT OVL Sub ManP"
{
    EventSubscriberInstance = Manual;
    [EventSubscriber(ObjectType::Page, Page::"LT OVL Card", 'OnBeforeValidateEvent', 'ManP', false, false)]
    local procedure H()
    var Log: Codeunit "LT OVL Log";
    begin
        Log.Add('SMP');
    end;
}

page 85123 "LT OVL Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(ExtTab; Rec.ExtTab) { ApplicationArea = All; }
                field(ExtTabA; Rec.ExtTabA) { ApplicationArea = All; }
                field(ExtPag; Rec.ExtPag) { ApplicationArea = All; }
                field(ExtPagA; Rec.ExtPagA) { ApplicationArea = All; }
                field(SubTB; Rec.SubTB) { ApplicationArea = All; }
                field(SubTA; Rec.SubTA) { ApplicationArea = All; }
                field(SubPB; Rec.SubPB) { ApplicationArea = All; }
                field(SubPA; Rec.SubPA) { ApplicationArea = All; }
                field(ManT; Rec.ManT) { ApplicationArea = All; }
                field(ManP; Rec.ManP) { ApplicationArea = All; }
                field(Rel; Rec.Rel) { ApplicationArea = All; }
                field(RelNV; Rec.RelNV) { ApplicationArea = All; }
                field(RelPg; Rec.RelPg) { ApplicationArea = All; TableRelation = "LT OVL Master";  }
                field(NotBl; Rec.NotBl) { ApplicationArea = All; }
                field(Numr; Rec.Numr) { ApplicationArea = All; }
                field(ChAl; Rec.ChAl) { ApplicationArea = All; }
                field(PgNum; Rec.PgNum) { ApplicationArea = All; Numeric = true;  }
                field(PgChAl; Rec.PgChAl) { ApplicationArea = All; CharAllowed = 'AZ';  }
                field(PgNotBl; Rec.PgNotBl) { ApplicationArea = All; NotBlank = true;  }
                field(Multi; Rec.Multi) { ApplicationArea = All; MultiLine = true;  }
                field(Assist; Rec.Assist) { ApplicationArea = All; trigger OnAssistEdit() var Log: Codeunit "LT OVL Log"; begin Log.Add('AE'); end;  }
                field(Look; Rec.Look) { ApplicationArea = All; trigger OnLookup(var Text: Text): Boolean var Log: Codeunit "LT OVL Log"; begin Log.Add('LK'); end;  }
                field(Drill; Rec.Drill) { ApplicationArea = All; trigger OnDrillDown() var Log: Codeunit "LT OVL Log"; begin Log.Add('DD'); end;  }
                field(Mail; Rec.Mail) { ApplicationArea = All; }
                field(LinkFld; Rec.LinkFld) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
                field(CodeT; Rec.CodeT) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(TLook; Rec.TLook) { ApplicationArea = All; }
                field(GRec; GRec.Plain) { ApplicationArea = All; }
                field(VarCode; VarCode) { ApplicationArea = All; }
                field(VarPlain; VarPlain) { ApplicationArea = All; }
                field(VarTrig; VarTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('V'); end; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    var VarPlain: Text[10]; VarTrig: Text[10]; VarCode: Code[10]; GRec: Record "LT OVL Row";
}

pageextension 85123 "LT OVL Card Ext" extends "LT OVL Card"
{
    layout
    {
        addlast(G)
        {
            field(ExtNew; Rec.ExtNew) { ApplicationArea = All; }
        }
        modify(ExtPag)
        {
            trigger OnBeforeValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('XPB'); end;
        }
        modify(ExtPagA)
        {
            trigger OnAfterValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('XPA'); end;
        }
    }
}

page 85124 "LT OVL Bare Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85125 "LT OVL List"
{
    PageType = List;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85126 "LT OVL Doc"
{
    PageType = Document;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85127 "LT OVL Wks"
{
    PageType = Worksheet;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85128 "LT OVL Part"
{
    PageType = ListPart;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    
    
}

page 85129 "LT OVL Temp Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
    trigger OnOpenPage()
    begin
        Rec."No." := 'K1'; Rec.Insert(); Rec."No." := 'K2'; Rec.Insert(); Rec."No." := 'K3'; Rec.Insert();
        Rec.FindFirst();
    end;
}

page 85130 "LT OVL Temp List"
{
    PageType = List;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(TabTrig; Rec.TabTrig) { ApplicationArea = All; }
                field(PagTrig; Rec.PagTrig) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P'); end;  }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(CodeF; Rec.CodeF) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
    trigger OnOpenPage()
    begin
        Rec."No." := 'K1'; Rec.Insert(); Rec."No." := 'K2'; Rec.Insert(); Rec."No." := 'K3'; Rec.Insert();
        Rec.FindFirst();
    end;
}

page 85131 "LT OVL Mod Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    trigger OnModifyRecord(): Boolean var Log: Codeunit "LT OVL Log"; begin Log.Add('PM'); end;
}

page 85135 "LT OVL Dbl Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Plain2; Rec.Plain) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVL Log"; begin Log.Add('P2'); end; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85136 "LT OVL Delay Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

page 85132 "LT OVL Host"
{
    PageType = Card;
    SourceTable = "LT OVL Master";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "LT OVL Part") { ApplicationArea = All; }
        }
    }
}

page 85134 "LT OVL Link Part"
{
    PageType = ListPart;
    SourceTable = "LT OVL Master";
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }
}

page 85133 "LT OVL Link Card"
{
    PageType = Card;
    SourceTable = "LT OVL Row";
    ApplicationArea = All;
    
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(LinkFld; Rec.LinkFld) { ApplicationArea = All; }
                part(Sub; "LT OVL Link Part") { ApplicationArea = All; SubPageLink = "No." = field(LinkFld); }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVL Log"; begin Log.Add('ACT'); end; } } }
    
}

codeunit 85153 "LT OVL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "LT OVL Log";
        ManT: Codeunit "LT OVL Sub ManT";
        ManP: Codeunit "LT OVL Sub ManP";
        Row: Record "LT OVL Row";
        R: Text;
        Failed: Boolean;
        DbField: Integer;

    local procedure Seed()
    var
        M: Record "LT OVL Master";
    begin
        R := '';
        Failed := false;
        UnbindSubscription(ManT);
        UnbindSubscription(ManP);
        Row.Reset();
        Row.DeleteAll();
        M.DeleteAll();
        M."No." := 'M1'; M.Insert();
        M."No." := 'ABCDEFGHIJKL'; M.Insert();
        Clear(Row); Row."No." := 'K1'; Row.Insert();
        Clear(Row); Row."No." := 'K2'; Row.Insert();
        Clear(Row); Row."No." := 'K3'; Row.Insert();
        Commit();
    end;

    local procedure Db(K: Code[10]; F: Integer): Text
    var
        Rw: Record "LT OVL Row";
        RR: RecordRef;
    begin
        if not Rw.Get(K) then
            exit('norow/' + Format(Rw.Count()));
        RR.GetTable(Rw);
        exit('''' + Format(RR.Field(F).Value()) + '''/' + Format(Rw.Count()));
    end;

    local procedure Note(): Text
    var
        M: Record "LT OVL Master";
    begin
        M.Get('M1');
        exit('''' + M.Note + '''');
    end;

    local procedure Ended(Phase: Text)
    var
        T: Text;
    begin
        Failed := false;
        T := GetLastErrorText();
        if T = 'NOERR' then
            exit;
        Failed := true;
        T := T.Replace('Validation error for Field: ', 'VE:').Replace(',  Message = ', ' M=');
        T := T.Replace('The length of the string is ', 'LEN:').Replace(', but it must be less than or equal to ', '<=');
        T := T.Replace(' characters. Value: ', ' v=').Replace(' (Select Refresh to discard errors)', ' (R)');
        R += ' ' + Phase + '!' + GetLastErrorCode() + '[' + T + ']';
        ClearLastError();
    end;

    local procedure Done(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
        Got: Text;
    begin
        Got := R + ' log=' + Log.Dump();
        Assert.AreEqual(Expected, Got.Trim(), Cell);
    end;

    [Test]
    procedure F_Plain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Plain');
    end;

    [Test]
    procedure F_TabTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_TabTrig');
    end;

    [Test]
    procedure F_PagTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PagTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PagTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 4);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 4);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PagTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_PagTrig');
    end;

    [Test]
    procedure F_ExtTab()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ExtTab.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ExtTab.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 5);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 5);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ExtTab M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ExtTab');
    end;

    [Test]
    procedure F_ExtTabA()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ExtTabA.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ExtTabA.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 6);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 6);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ExtTabA M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ExtTabA');
    end;

    [Test]
    procedure F_ExtPag()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ExtPag.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ExtPag.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 7);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 7);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ExtPag M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ExtPag');
    end;

    [Test]
    procedure F_ExtPagA()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ExtPagA.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ExtPagA.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 8);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 8);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ExtPagA M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ExtPagA');
    end;

    [Test]
    procedure F_SubTB()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.SubTB.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.SubTB.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 9);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 9);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:SubTB M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_SubTB');
    end;

    [Test]
    procedure F_SubTA()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.SubTA.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.SubTA.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 10);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 10);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:SubTA M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_SubTA');
    end;

    [Test]
    procedure F_SubPB()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.SubPB.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.SubPB.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 11);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 11);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:SubPB M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_SubPB');
    end;

    [Test]
    procedure F_SubPA()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.SubPA.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.SubPA.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 12);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 12);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:SubPA M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_SubPA');
    end;

    [Test]
    procedure F_ManT()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ManT.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ManT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 13);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 13);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ManT M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ManT');
    end;

    [Test]
    procedure F_ManP()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ManP.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ManP.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 14);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 14);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ManP M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ManP');
    end;

    [Test]
    procedure F_RelNV()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.RelNV.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RelNV.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 16);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 16);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:RelNV M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_RelNV');
    end;

    [Test]
    procedure F_RelPg()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.RelPg.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RelPg.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 17);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 17);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:RelPg M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_RelPg');
    end;

    [Test]
    procedure F_NotBl()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NotBl.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.NotBl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 18);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 18);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_NotBl');
    end;

    [Test]
    procedure F_PgNotBl()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PgNotBl.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PgNotBl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 23);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 23);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_PgNotBl');
    end;

    [Test]
    procedure F_Multi()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Multi.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Multi.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 24);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 24);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Multi');
    end;

    [Test]
    procedure F_Assist()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Assist.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Assist.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 25);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 25);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Assist');
    end;

    [Test]
    procedure F_Look()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Look.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Look.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 26);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 26);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Look');
    end;

    [Test]
    procedure F_Drill()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Drill.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Drill.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 27);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 27);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Drill');
    end;

    [Test]
    procedure F_Mail()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Mail.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Mail.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 28);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 28);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Mail');
    end;

    [Test]
    procedure F_LinkFld()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.LinkFld.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.LinkFld.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 29);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 29);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_LinkFld');
    end;

    [Test]
    procedure F_ManT_Bound()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        BindSubscription(ManT);
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ManT.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ManT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 13);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 13);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ManT M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ManT_Bound');
    end;

    [Test]
    procedure F_ManP_Bound()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        BindSubscription(ManP);
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ManP.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ManP.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 14);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 14);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ManP M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'F_ManP_Bound');
    end;

    [Test]
    procedure F_Rel_NoMatch()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Rel.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Rel.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 15);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 15);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:Rel M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_Rel_NoMatch');
    end;

    [Test]
    procedure F_Rel_Match()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Rel.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Rel.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 15);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 15);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:Rel M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_Rel_Match');
    end;

    [Test]
    procedure F_RelPg_Match()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.RelPg.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RelPg.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 17);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 17);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:RelPg M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_RelPg_Match');
    end;

    [Test]
    procedure F_Numr_Letters()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Numr.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 19);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 19);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:Numr M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] v= close=ok db=''''/3 log=', 'F_Numr_Letters');
    end;

    [Test]
    procedure F_Numr_Digits()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('123456789012'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Numr.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 19);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 19);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=123456789012 close!TestWrapped[LEN:12<=10 v=123456789012] close2=ok db=''''/3 log=', 'F_Numr_Digits');
    end;

    [Test]
    procedure F_PgNum_Letters()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PgNum.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PgNum.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 21);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 21);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PgNum M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''PgNum''. Only numeric characters are allowed in field. (R)''] v= close=ok db=''''/3 log=', 'F_PgNum_Letters');
    end;

    [Test]
    procedure F_PgNum_Digits()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PgNum.SetValue('123456789012'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PgNum.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 21);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 21);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=123456789012 close!TestWrapped[LEN:12<=10 v=123456789012] close2=ok db=''''/3 log=', 'F_PgNum_Digits');
    end;

    [Test]
    procedure F_ChAl_Allowed()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ChAl.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ChAl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 20);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 20);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_ChAl_Allowed');
    end;

    [Test]
    procedure F_ChAl_Disallowed()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ChAl.SetValue('123456789012'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ChAl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 20);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 20);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:ChAl M=''The character 1 is not valid in this field. You can specify the following characters: AZ. (R)''] v= close=ok db=''''/3 log=', 'F_ChAl_Disallowed');
    end;

    [Test]
    procedure F_PgChAl_Allowed()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PgChAl.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PgChAl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 22);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 22);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_PgChAl_Allowed');
    end;

    [Test]
    procedure F_PgChAl_Disallowed()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PgChAl.SetValue('123456789012'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PgChAl.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 22);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 22);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PgChAl M=''The character 1 is not valid in this field. You can specify the following characters: AZ. (R)''] v= close=ok db=''''/3 log=', 'F_PgChAl_Disallowed');
    end;

    [Test]
    procedure F_CodeF_Lower()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeF.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeF.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 30);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_CodeF_Lower');
    end;

    [Test]
    procedure F_CodeF_Upper()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeF.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeF.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 30);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_CodeF_Upper');
    end;

    [Test]
    procedure F_CodeT_Lower()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeT.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 31);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 31);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:CodeT M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_CodeT_Lower');
    end;

    [Test]
    procedure F_CodeT_Upper()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeT.SetValue('ABCDEFGHIJKL'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 31);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 31);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:CodeT M=''LEN:12<=10 v=ABCDEFGHIJKL (R)''] v= close=ok db=''''/3 log=', 'F_CodeT_Upper');
    end;

    [Test]
    procedure F_Plain_Exact()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghij'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghij close=ok db=''abcdefghij''/3 log=', 'F_Plain_Exact');
    end;

    [Test]
    procedure F_TabTrig_Exact()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghij'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghij close=ok db=''abcdefghij''/3 log=T', 'F_TabTrig_Exact');
    end;

    [Test]
    procedure F_VarPlain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.VarPlain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VarPlain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:VarPlain M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok log=', 'F_VarPlain');
    end;

    [Test]
    procedure F_VarTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.VarTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VarTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:VarTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok log=', 'F_VarTrig');
    end;

    [Test]
    procedure F_Bare_Plain()
    var
        P: TestPage "LT OVL Bare Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Bare_Plain');
    end;

    [Test]
    procedure F_ModRec_Plain()
    var
        P: TestPage "LT OVL Mod Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_ModRec_Plain');
    end;

    [Test]
    procedure F_LinkPart_Plain()
    var
        P: TestPage "LT OVL Link Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_LinkPart_Plain');
    end;

    [Test]
    procedure F_LinkPart_LinkFld()
    var
        P: TestPage "LT OVL Link Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.LinkFld.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.LinkFld.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 29);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 29);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/3 log=', 'F_LinkPart_LinkFld');
    end;

    [Test]
    procedure S_Next()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'S_Next');
    end;

    [Test]
    procedure S_Prev()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'prev=' + Format(P.Previous());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl prev=No db=''''/3 close=ok db=''''/3 log=', 'S_Prev');
    end;

    [Test]
    procedure S_First()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'first=' + Format(P.First());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl first=Yes db=''''/3 close=ok db=''''/3 log=', 'S_First');
    end;

    [Test]
    procedure S_Last()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'last=' + Format(P.Last());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl last=Yes db=''''/3 close=ok db=''''/3 log=', 'S_Last');
    end;

    [Test]
    procedure S_GoToRec()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            Row.Get('K3'); R += 'gtr=' + Format(P.GoToRecord(Row));
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl gtr=No db=''''/3 close=ok db=''''/3 log=', 'S_GoToRec');
    end;

    [Test]
    procedure S_GoToKey()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'gtk=' + Format(P.GoToKey('K3'));
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl gtk=No db=''''/3 close=ok db=''''/3 log=', 'S_GoToKey');
    end;

    [Test]
    procedure S_New()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.New(); R += 'new=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl new=ok db=''''/3 close=ok db=''''/3 log=', 'S_New');
    end;

    [Test]
    procedure S_Action()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Act.Invoke(); R += 'act=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl act=ok db=''''/3 close=ok db=''''/3 log=', 'S_Action');
    end;

    [Test]
    procedure S_SetOther()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Other.SetValue('x'); R += 'oth=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl oth=ok db=''''/3 close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'S_SetOther');
    end;

    [Test]
    procedure S_SetOtherTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.TabTrig.SetValue('x'); R += 'oth=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl  step!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] close=ok db=''''/3 log=', 'S_SetOtherTrig');
    end;

    [Test]
    procedure S_SetOtherPagTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.PagTrig.SetValue('x'); R += 'oth=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl  step!TestValidation[VE:PagTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] close=ok db=''''/3 log=', 'S_SetOtherPagTrig');
    end;

    [Test]
    procedure S_ReadOther()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'no=' + P."No.".Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl no=K2 db=''''/3 close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'S_ReadOther');
    end;

    [Test]
    procedure S_SetSame()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Plain.SetValue('ok'); R += 'same=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl same=ok db=''''/3 close=ok db=''ok''/3 log=', 'S_SetSame');
    end;

    [Test]
    procedure S_SetSameLong()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Plain.SetValue('mnopqrstuvwxy'); R += 'same=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl same=ok db=''''/3 close!TestWrapped[LEN:13<=10 v=mnopqrstuvwxy] close2=ok db=''''/3 log=', 'S_SetSameLong');
    end;

    [Test]
    procedure S_OK()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.OK().Invoke(); R += 'okb=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        Done('set=ok v=abcdefghijkl okb=ok db=''''/3 log=', 'S_OK');
    end;

    [Test]
    procedure T_SetOther()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Other.SetValue('x'); R += 'oth=ok';
            R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= oth=ok db=''''/3 close=ok db=''''/3 log=', 'T_SetOther');
    end;

    [Test]
    procedure T_SetSame()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.TabTrig.SetValue('ok'); R += 'same=ok';
            R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= same=ok db=''''/3 close=ok db=''ok''/3 log=T', 'T_SetSame');
    end;

    [Test]
    procedure T_Next()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= next=No db=''''/3 close=ok db=''''/3 log=', 'T_Next');
    end;

    [Test]
    procedure S_Next_TwoClose()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'S_Next_TwoClose');
    end;

    [Test]
    procedure S_Code_Next()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeF.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeF.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 30);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL next=No db=''''/3 close=ok db=''''/3 log=', 'S_Code_Next');
    end;

    [Test]
    procedure N_OpenNew_Plain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenNew();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'N_OpenNew_Plain');
    end;

    [Test]
    procedure N_OpenNew_TabTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenNew();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=norow/3 log=', 'N_OpenNew_TabTrig');
    end;

    [Test]
    procedure N_New_Plain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'N_New_Plain');
    end;

    [Test]
    procedure N_New_TabTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=norow/3 log=', 'N_New_TabTrig');
    end;

    [Test]
    procedure N_New_CodeF()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.CodeF.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeF.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 30);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJKL close!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] close2=ok db=''''/4 log=', 'N_New_CodeF');
    end;

    [Test]
    procedure N_NoKey_Plain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'N_NoKey_Plain');
    end;

    [Test]
    procedure N_New_Plain_Prev()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'prev=' + Format(P.Previous());
            R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl prev=No db=''''/4 close=ok db=''''/4 log=', 'N_New_Plain_Prev');
    end;

    [Test]
    procedure N_New_Plain_New()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.New(); R += 'new=ok';
            R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl new=ok db=''''/4 close=ok db=''''/4 log=', 'N_New_Plain_New');
    end;

    [Test]
    procedure P_List_Plain_Close()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'P_List_Plain_Close');
    end;

    [Test]
    procedure P_List_Plain_Next()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'P_List_Plain_Next');
    end;

    [Test]
    procedure P_List_TabTrig()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok db=''''/3 log=', 'P_List_TabTrig');
    end;

    [Test]
    procedure P_List_PagTrig()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PagTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PagTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 4);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 4);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PagTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok db=''''/3 log=', 'P_List_PagTrig');
    end;

    [Test]
    procedure P_List_New_Plain()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'P_List_New_Plain');
    end;

    [Test]
    procedure P_Doc_Plain_Close()
    var
        P: TestPage "LT OVL Doc";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'P_Doc_Plain_Close');
    end;

    [Test]
    procedure P_Doc_Plain_Next()
    var
        P: TestPage "LT OVL Doc";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'P_Doc_Plain_Next');
    end;

    [Test]
    procedure P_Doc_TabTrig()
    var
        P: TestPage "LT OVL Doc";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'P_Doc_TabTrig');
    end;

    [Test]
    procedure P_Doc_PagTrig()
    var
        P: TestPage "LT OVL Doc";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PagTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PagTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 4);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 4);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PagTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'P_Doc_PagTrig');
    end;

    [Test]
    procedure P_Doc_New_Plain()
    var
        P: TestPage "LT OVL Doc";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'P_Doc_New_Plain');
    end;

    [Test]
    procedure P_Wks_Plain_Close()
    var
        P: TestPage "LT OVL Wks";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'P_Wks_Plain_Close');
    end;

    [Test]
    procedure P_Wks_Plain_Next()
    var
        P: TestPage "LT OVL Wks";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'P_Wks_Plain_Next');
    end;

    [Test]
    procedure P_Wks_TabTrig()
    var
        P: TestPage "LT OVL Wks";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok db=''''/3 log=', 'P_Wks_TabTrig');
    end;

    [Test]
    procedure P_Wks_PagTrig()
    var
        P: TestPage "LT OVL Wks";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.PagTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PagTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 4);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 4);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:PagTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok db=''''/3 log=', 'P_Wks_PagTrig');
    end;

    [Test]
    procedure P_Wks_New_Plain()
    var
        P: TestPage "LT OVL Wks";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'P_Wks_New_Plain');
    end;

    [Test]
    procedure P_List_Plain_First()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'first=' + Format(P.First());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl first=No db=''''/3 close=ok db=''''/3 log=', 'P_List_Plain_First');
    end;

    [Test]
    procedure P_List_Plain_Action()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Act.Invoke(); R += 'act=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl act=ok db=''''/3 close=ok db=''''/3 log=', 'P_List_Plain_Action');
    end;

    [Test]
    procedure M_TCard_Plain_Close()
    var
        P: TestPage "LT OVL Temp Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok log=', 'M_TCard_Plain_Close');
    end;

    [Test]
    procedure M_TCard_Plain_Next()
    var
        P: TestPage "LT OVL Temp Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next()); R += ' back=' + Format(P.Previous()) + ' v=' + P.Plain.Value();
            
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No back=No v=abcdefghijkl close=ok log=', 'M_TCard_Plain_Next');
    end;

    [Test]
    procedure M_TCard_TabTrig()
    var
        P: TestPage "LT OVL Temp Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok log=', 'M_TCard_TabTrig');
    end;

    [Test]
    procedure M_TList_Plain_Close()
    var
        P: TestPage "LT OVL Temp List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok log=', 'M_TList_Plain_Close');
    end;

    [Test]
    procedure M_TList_Plain_Next()
    var
        P: TestPage "LT OVL Temp List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next()); R += ' back=' + Format(P.Previous()) + ' v=' + P.Plain.Value();
            
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No back=No v=abcdefghijkl close=ok log=', 'M_TList_Plain_Next');
    end;

    [Test]
    procedure M_TList_TabTrig()
    var
        P: TestPage "LT OVL Temp List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok log=', 'M_TList_TabTrig');
    end;

    [Test]
    [HandlerFunctions('H_R_Modal_Plain_OK')]
    procedure R_Modal_Plain_OK()
    begin
        Seed();
        Log.Clear();
        DbField := 2;
        Row.Get('K2');
        asserterror
        begin
            Page.RunModal(Page::"LT OVL Card", Row);
            R += 'run=ok db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        Done('set=ok OK=okrun=ok db=''''/3 log=', 'R_Modal_Plain_OK');
    end;

    [ModalPageHandler]
    procedure H_R_Modal_Plain_OK(var P: TestPage "LT OVL Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl');
            R += 'set=ok';
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            P.OK().Invoke();
            R += ' OK=ok';
            Error('NOERR');
        end;
        Ended('OK');
    end;

    [Test]
    [HandlerFunctions('H_R_Modal_Plain_Close')]
    procedure R_Modal_Plain_Close()
    begin
        Seed();
        Log.Clear();
        DbField := 2;
        Row.Get('K2');
        asserterror
        begin
            Page.RunModal(Page::"LT OVL Card", Row);
            R += 'run=ok db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        Done('set=ok Close!TestWrapped[LEN:12<=10 v=abcdefghijkl]run=ok db=''''/3 log=', 'R_Modal_Plain_Close');
    end;

    [ModalPageHandler]
    procedure H_R_Modal_Plain_Close(var P: TestPage "LT OVL Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl');
            R += 'set=ok';
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            P.Close();
            R += ' Close=ok';
            Error('NOERR');
        end;
        Ended('Close');
    end;

    [Test]
    [HandlerFunctions('H_R_Modal_TabTrig_OK')]
    procedure R_Modal_TabTrig_OK()
    begin
        Seed();
        Log.Clear();
        DbField := 3;
        Row.Get('K2');
        asserterror
        begin
            Page.RunModal(Page::"LT OVL Card", Row);
            R += 'run=ok db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] OK=okrun=ok db=''''/3 log=', 'R_Modal_TabTrig_OK');
    end;

    [ModalPageHandler]
    procedure H_R_Modal_TabTrig_OK(var P: TestPage "LT OVL Card")
    begin
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl');
            R += 'set=ok';
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            P.OK().Invoke();
            R += ' OK=ok';
            Error('NOERR');
        end;
        Ended('OK');
    end;

    [Test]
    [HandlerFunctions('H_R_Modal_Plain_Cancel')]
    procedure R_Modal_Plain_Cancel()
    begin
        Seed();
        Log.Clear();
        DbField := 2;
        Row.Get('K2');
        asserterror
        begin
            Page.RunModal(Page::"LT OVL Card", Row);
            R += 'run=ok db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        Done('set=ok Cancel!TestActionNotFound[The built-in action = Cancel is not found on the page.] run!TestWrapped[LEN:12<=10 v=abcdefghijkl] log=', 'R_Modal_Plain_Cancel');
    end;

    [ModalPageHandler]
    procedure H_R_Modal_Plain_Cancel(var P: TestPage "LT OVL Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl');
            R += 'set=ok';
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            P.Cancel().Invoke();
            R += ' Cancel=ok';
            Error('NOERR');
        end;
        Ended('Cancel');
    end;

    [Test]
    procedure R_Trap_Plain()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.Trap();
        Row.Get('K2');
        Page.Run(Page::"LT OVL Card", Row);
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'R_Trap_Plain');
    end;

    [Test]
    procedure R_Trap_TabTrig()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.Trap();
        Row.Get('K2');
        Page.Run(Page::"LT OVL Card", Row);
        Log.Clear();
        asserterror
        begin
            P.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok db=''''/3 log=', 'R_Trap_TabTrig');
    end;

    [Test]
    procedure L_Part_Plain_HostClose()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'L_Part_Plain_HostClose');
    end;

    [Test]
    procedure L_Part_TabTrig()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.TabTrig.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.TabTrig.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 3);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 3);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:TabTrig M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok db=''''/3 log=', 'L_Part_TabTrig');
    end;

    [Test]
    procedure L_Part_Plain_Next()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(H.Lines.Next());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No db=''''/3 close=ok db=''''/3 log=', 'L_Part_Plain_Next');
    end;

    [Test]
    procedure L_Part_Plain_SetHost()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            H.Note.SetValue('x'); R += 'host=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl  step!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] close=ok db=''''/3 log=', 'L_Part_Plain_SetHost');
    end;

    [Test]
    procedure L_Part_Plain_SetOther()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            H.Lines.Other.SetValue('x'); R += 'oth=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl oth=ok db=''''/3 close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'L_Part_Plain_SetOther');
    end;

    [Test]
    procedure L_Part_Plain_HostRead()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'hn=' + H."No.".Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl hn=M1 db=''''/3 close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'L_Part_Plain_HostRead');
    end;

    [Test]
    procedure L_Part_Plain_New()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        H.Lines.New();
        H.Lines."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            H.Lines.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Lines.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/4 log=', 'L_Part_Plain_New');
    end;

    [Test]
    procedure L_Host_Note_ReadPart()
    var
        H: TestPage "LT OVL Host";
    begin
        Seed();
        Log.Clear();
        H.OpenEdit();
        H.GoToKey('M1');
        H.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            H.Note.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + H.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'pv=' + H.Lines.Plain.Value();
            R += ' db=' + Note();
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            H.Close(); R += ' close=ok'; R += ' db=' + Note();
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                H.Close();
                R += ' close2=ok'; R += ' db=' + Note();
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl pv= db='''' close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db='''' log=', 'L_Host_Note_ReadPart');
    end;

    [Test]
    procedure H_Next_Read()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value(); R += ' gle=' + GetLastErrorText() + ' n=' + Format(P.ValidationErrorCount());
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No no=K2 v=abcdefghijkl gle=The length of the string is 12, but it must be less than or equal to 10 characters. Value: abcdefghijkl n=1 db=''''/3 close=ok db=''''/3 log=', 'H_Next_Read');
    end;

    [Test]
    procedure H_Next_SetShort()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next()); P.Plain.SetValue('ok'); R += ' same=ok';
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No same=ok db=''''/3 close=ok db=''''/3 log=', 'H_Next_SetShort');
    end;

    [Test]
    procedure H_Next_Next()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'next=' + Format(P.Next()); R += ' next2=' + Format(P.Next()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl next=No next2=No no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_Next_Next');
    end;

    [Test]
    procedure H_First_Read()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'first=' + Format(P.First()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl first=Yes no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_First_Read');
    end;

    [Test]
    procedure H_Last_Read()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'last=' + Format(P.Last()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl last=Yes no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_Last_Read');
    end;

    [Test]
    procedure H_New_Read()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.New(); R += 'new=ok'; R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl new=ok no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_New_Read');
    end;

    [Test]
    procedure H_Action_Read()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            P.Act.Invoke(); R += 'act=ok'; R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl act=ok no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_Action_Read');
    end;

    [Test]
    procedure H_List_First_Read()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'first=' + Format(P.First()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl first=No no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_List_First_Read');
    end;

    [Test]
    procedure H_List_Last_Read()
    var
        P: TestPage "LT OVL List";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'last=' + Format(P.Last()); R += ' no=' + P."No.".Value() + ' v=' + P.Plain.Value();
            R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl last=Yes no=K2 v=abcdefghijkl db=''''/3 close=ok db=''''/3 log=', 'H_List_Last_Read');
    end;

    [Test]
    procedure N_New_Short()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('ab'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'cnt=' + Db('K9', 2);
            R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ab cnt=''''/4 db=''''/4 close=ok db=''ab''/4 log=', 'N_New_Short');
    end;

    [Test]
    procedure N_Delay_Long()
    var
        P: TestPage "LT OVL Delay Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=norow/3 log=', 'N_Delay_Long');
    end;

    [Test]
    procedure N_Delay_Short()
    var
        P: TestPage "LT OVL Delay Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('ab'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ab close=ok db=''ab''/4 log=', 'N_Delay_Short');
    end;

    [Test]
    procedure N_Delay_Next()
    var
        P: TestPage "LT OVL Delay Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        P.New();
        P."No.".SetValue('K9');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            R += ' ';
            R += 'prev=' + Format(P.Previous());
            R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('step');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K9', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K9', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl prev=No db=norow/3 close=ok db=norow/3 log=', 'N_Delay_Next');
    end;

    [Test]
    procedure F_TLook()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.TLook.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.TLook.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 33);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 33);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_TLook');
    end;

    [Test]
    procedure F_ExtNew()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.ExtNew.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.ExtNew.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok log=', 'F_ExtNew');
    end;

    [Test]
    procedure F_GRec()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.GRec.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.GRec.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:GRec M=''LEN:12<=10 v=abcdefghijkl''] v= close=ok log=', 'F_GRec');
    end;

    [Test]
    procedure F_VarCode_Lower()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.VarCode.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VarCode.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:VarCode M=''LEN:12<=10 v=ABCDEFGHIJKL''] v= close=ok log=', 'F_VarCode_Lower');
    end;

    [Test]
    procedure F_Dbl_Plain()
    var
        P: TestPage "LT OVL Dbl Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghijkl close!TestWrapped[LEN:12<=10 v=abcdefghijkl] close2=ok db=''''/3 log=', 'F_Dbl_Plain');
    end;

    [Test]
    procedure F_Dbl_Trig()
    var
        P: TestPage "LT OVL Dbl Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain2.SetValue('abcdefghijkl'); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain2.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; 
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; 
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set!TestValidation[VE:Plain2 M=''LEN:12<=10 v=abcdefghijkl (R)''] v= close=ok log=', 'F_Dbl_Trig');
    end;

    [Test]
    procedure F_Plain_TrailSpace()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghij  '); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Plain.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 2);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 2);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=abcdefghij   close!TestWrapped[LEN:12<=10 v=abcdefghij  ] close2=ok db=''''/3 log=', 'F_Plain_TrailSpace');
    end;

    [Test]
    procedure F_Code_Spaces()
    var
        P: TestPage "LT OVL Card";
    begin
        Seed();
        Log.Clear();
        P.OpenEdit();
        P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.CodeF.SetValue('  abcdefghij  '); R += 'set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.CodeF.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' close=ok'; R += ' db=' + Db('K2', 30);
            Commit();
            Error('NOERR');
        end;
        Ended('close');
        if Failed then begin
            asserterror
            begin
                P.Close();
                R += ' close2=ok'; R += ' db=' + Db('K2', 30);
                Commit();
                Error('NOERR');
            end;
            Ended('close2');
        end;
        Done('set=ok v=ABCDEFGHIJ close=ok db=''ABCDEFGHIJ''/3 log=', 'F_Code_Spaces');
    end;
}
