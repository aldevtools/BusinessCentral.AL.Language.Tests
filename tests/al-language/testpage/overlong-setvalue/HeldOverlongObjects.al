// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): the objects. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
table 90900 "LT OVH Row"
{
    fields
    {
        field(1; "No."; Code[10]) {  }
        field(2; Plain; Text[10]) {  }
        field(3; Other; Text[10]) {  }
        field(4; Third; Text[10]) {  }
        field(5; Trig; Text[10]) { trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('T'); end; }
        field(6; Shrt; Text[2]) {  }
        field(7; Numr; Text[10]) { Numeric = true; }
        field(8; NumrC; Code[10]) { Numeric = true; }
        field(9; FFlt; Code[10]) { FieldClass = FlowFilter; }
        field(10; Flow; Text[10]) { FieldClass = FlowField; CalcFormula = lookup("LT OVH Head".Note where("No." = field(Doc))); }
        field(11; Sec; Code[10]) {  }
        field(12; Doc; Code[10]) {  }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Sec) { }
    }
    trigger OnInsert() var Log: Codeunit "LT OVH Log"; begin Log.Add('INS'); end;
    trigger OnModify() var Log: Codeunit "LT OVH Log"; begin Log.Add('MOD'); end;
}

table 90901 "LT OVH Head"
{
    fields
    {
        field(1; "No."; Code[10]) {  }
        field(2; Note; Text[10]) {  }
        field(3; NTrig; Text[10]) { trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('NT'); end; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90902 "LT OVH Num Key"
{
    fields
    {
        field(1; "No."; Code[10]) { Numeric = true; }
        field(2; Note; Text[10]) {  }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 90903 "LT OVH Text Key"
{
    fields
    {
        field(1; "No."; Text[10]) {  }
        field(2; Note; Text[10]) {  }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the log of every test codeunit of this folder. A test end rolls tables back, not this log. Each
// test clears the log in Seed() before its first step, so no entry of one test or codeunit is read by another.
codeunit 90900 "LT OVH Log"
{
    SingleInstance = true;
    var
        Entries: Text;
        Kept: Text;

    procedure Clear() begin Entries := ''; end;
    procedure Add(E: Text) begin Entries += E + ' '; end;
    procedure Dump(): Text begin exit(Entries); end;
    procedure Keep(T: Text) begin Kept := T; end;
    procedure TakePrev() T: Text
    begin
        if Kept <> '' then
            T := 'PREV[' + Kept + '] ';
        Kept := 'start';
    end;

    procedure GetKept(): Text begin exit(Kept); end;
}

page 90900 "LT OVH Card"
{
    PageType = Card;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Numr; Rec.Numr) { ApplicationArea = All; }
                field(NumrC; Rec.NumrC) { ApplicationArea = All; }
                field(FFlt; Rec.FFlt) { ApplicationArea = All; }
                field(Sec; Rec.Sec) { ApplicationArea = All; }
                field(Flow; Rec.Flow) { ApplicationArea = All; }
                field(FlowE; Rec.Flow) { ApplicationArea = All; Editable = true; }
                field(Look; Rec.Third) { ApplicationArea = All; trigger OnLookup(var Text: Text): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('LK'); end; }
                field(Drill; Rec.Third) { ApplicationArea = All; trigger OnDrillDown() var Log: Codeunit "LT OVH Log"; begin Log.Add('DR'); end;}
                field(Assist; Rec.Third) { ApplicationArea = All; trigger OnAssistEdit() var Log: Codeunit "LT OVH Log"; begin Log.Add('AS'); end;}
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90901 "LT OVH List"
{
    PageType = List;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90902 "LT OVH Std"
{
    PageType = StandardDialog;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
}

page 90903 "LT OVH Conf"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
}

page 90904 "LT OVH Delay"
{
    PageType = Card;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90905 "LT OVH Part"
{
    PageType = ListPart;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90907 "LT OVH Host"
{
    PageType = Card;
    SourceTable = "LT OVH Head";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(NTrig; Rec.NTrig) { ApplicationArea = All; }
            }
            part(Lines; "LT OVH Part") { ApplicationArea = All; SubPageLink = Doc = field("No."); }
            part(LinB; "LT OVH Part") { ApplicationArea = All; SubPageLink = Doc = const('B'); }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('HACT'); end; } } }
}

page 90909 "LT OVH Num Key"
{
    PageType = Card;
    SourceTable = "LT OVH Num Key";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 90910 "LT OVH Text Key"
{
    PageType = Card;
    SourceTable = "LT OVH Text Key";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 90911 "LT OVH Plus"
{
    PageType = ListPlus;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90912 "LT OVH Nav"
{
    PageType = NavigatePage;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
}

page 90913 "LT OVH Temp"
{
    PageType = Card;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; } } }
    trigger OnOpenPage()
    begin
        Rec."No." := 'K2';
        Rec.Insert();
    end;
}

report 90900 "LT OVH Rep"
{
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "LT OVH Row";
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(Plain; Rec.Plain) { ApplicationArea = All; }
                    field(Other; Rec.Other) { ApplicationArea = All; }
                    field(Trig; Rec.Trig) { ApplicationArea = All; }
                    field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                    field(Numr; Rec.Numr) { ApplicationArea = All; }
                    field(NumrC; Rec.NumrC) { ApplicationArea = All; }
                }
            }
        }
    }
}

page 90914 "LT OVH ConfAct"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('Act');  end; } action(Upd) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('Upd'); CurrPage.Update(true); end; } action(Sav) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('Sav'); CurrPage.SaveRecord(); end; } } }
}

page 90870 "LT OVH TCard"
{
    PageType = Card;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
                field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
            }
        }
    }
    actions { area(Processing) {
        action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; }
        action(ActUpd) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('AU'); CurrPage.Update(false); end; }
    } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

page 90871 "LT OVH TList"
{
    PageType = List;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
            }
            field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
            field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
        }
    }
    actions { area(Processing) {
        action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; }
        action(ActUpd) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('AU'); CurrPage.Update(false); end; }
    } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

page 90872 "LT OVH TStd"
{
    PageType = StandardDialog;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
                field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
            }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

page 90873 "LT OVH TConf"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Row";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Third; Rec.Third) { ApplicationArea = All; }
                field(Trig; Rec.Trig) { ApplicationArea = All; }
                field(Shrt; Rec.Shrt) { ApplicationArea = All; }
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
                field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
            }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

page 90874 "LT OVH THost"
{
    PageType = Card;
    SourceTable = "LT OVH Head";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(NTrig; Rec.NTrig) { ApplicationArea = All; }
                field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
                field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
            }
            part(Lines; "LT OVH Part") { ApplicationArea = All; SubPageLink = Doc = field("No."); }
        }
    }
    actions { area(Processing) {
        action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; }
        action(ActUpd) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('AU'); CurrPage.Update(false); end; }
    } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

page 90875 "LT OVH NoSrc"
{
    PageType = Card;
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Txt; TxtV) { ApplicationArea = All; }
                field(Upd; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(false); end; }
                field(UpdS; UpdV) { ApplicationArea = All; trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('U'); CurrPage.Update(true); end; }
            }
            part(Lines; "LT OVH Part") { ApplicationArea = All; }
        }
    }
    actions { area(Processing) {
        action(Act) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('ACT'); end; }
        action(ActUpd) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "LT OVH Log"; begin Log.Add('AU'); CurrPage.Update(false); end; }
    } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean var Log: Codeunit "LT OVH Log"; begin Log.Add('Q' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() var Log: Codeunit "LT OVH Log"; begin Log.Add('C'); end;
    var
        UpdV: Integer;
        TxtV: Text[30];
}

table 90904 "LT OVH Small"
{
    fields
    {
        field(1; "No."; Code[2]) {  }
        field(2; PT; Text[2]) {  }
        field(3; PC; Code[2]) {  }
        field(4; VT; Text[2]) { trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('T'); end; }
        field(5; VC; Code[2]) { trigger OnValidate() var Log: Codeunit "LT OVH Log"; begin Log.Add('T'); end; }
        field(6; RT; Text[2]) { TableRelation = "LT OVH Small"."No."; }
        field(7; RC; Code[2]) { TableRelation = "LT OVH Small"."No."; }
        field(8; FT; Text[2]) { FieldClass = FlowFilter; }
        field(9; FC; Code[2]) { FieldClass = FlowFilter; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 90876 "LT OVH Small"
{
    PageType = Card;
    SourceTable = "LT OVH Small";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(PT; Rec.PT) { ApplicationArea = All; }
                field(PC; Rec.PC) { ApplicationArea = All; }
                field(VT; Rec.VT) { ApplicationArea = All; }
                field(VC; Rec.VC) { ApplicationArea = All; }
                field(RT; Rec.RT) { ApplicationArea = All; }
                field(RC; Rec.RC) { ApplicationArea = All; }
                field(FT; Rec.FT) { ApplicationArea = All; }
                field(FC; Rec.FC) { ApplicationArea = All; }
            }
        }
    }
}

page 90877 "LT OVH Small List"
{
    PageType = List;
    SourceTable = "LT OVH Small";
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(PT; Rec.PT) { ApplicationArea = All; }
                field(PC; Rec.PC) { ApplicationArea = All; }
                field(VT; Rec.VT) { ApplicationArea = All; }
                field(VC; Rec.VC) { ApplicationArea = All; }
                field(RT; Rec.RT) { ApplicationArea = All; }
                field(RC; Rec.RC) { ApplicationArea = All; }
                field(FT; Rec.FT) { ApplicationArea = All; }
                field(FC; Rec.FC) { ApplicationArea = All; }
            }
        }
    }
}

page 90878 "LT OVH Small Glob"
{
    PageType = Card;
    ApplicationArea = All; 
    layout
    {
        area(Content)
        {
            group(G)
            {
                field(PT; G2.PT) { ApplicationArea = All; }
                field(PC; G2.PC) { ApplicationArea = All; }
                field(VT; G2.VT) { ApplicationArea = All; }
                field(VC; G2.VC) { ApplicationArea = All; }
                field(RT; G2.RT) { ApplicationArea = All; }
                field(RC; G2.RC) { ApplicationArea = All; }
            }
        }
    }
    var
        G2: Record "LT OVH Small";
}
