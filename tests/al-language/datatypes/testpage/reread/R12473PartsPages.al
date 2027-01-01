// Fixtures of R12473PartsTests.al: lists with parts, temporary pages, and cards with one part per trigger shape.
codeunit 99977 "RVQ Parts Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;
}

table 99865 "RVQ B"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

table 99866 "RVQ Sub"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Seq; Integer) { } field(3; Description; Text[30]) { } }
    keys { key(PK; "Line No.", Seq) { Clustered = true; } }
}

page 99884 "RVQ B ListPart"
{
    PageType = ListPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('lp.open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('lp.agr(' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('lp.agcr(' + Rec.Description + ')');
    end;
}

page 99885 "RVQ B CardPart"
{
    PageType = CardPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('cp.open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('cp.agr(' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('cp.agcr(' + Rec.Description + ')');
    end;
}

page 99886 "RVQ B WithList"
{
    PageType = List;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
        area(FactBoxes) { part(LP; "RVQ B ListPart") { SubPageLink = "Line No." = field("Line No."); } }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99887 "RVQ B WithCard"
{
    PageType = List;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
        area(FactBoxes) { part(CP; "RVQ B CardPart") { SubPageLink = "Line No." = field("Line No."); } }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99888 "RVQ B WithBoth"
{
    PageType = List;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
        area(FactBoxes)
        {
            part(LP; "RVQ B ListPart") { SubPageLink = "Line No." = field("Line No."); }
            part(CP; "RVQ B CardPart") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99889 "RVQ B Temp List"
{
    PageType = List;
    SourceTable = "RVQ B";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
        Rec."Line No." := 10000;
        Rec.Description := 'a';
        Rec.Insert();
        Rec."Line No." := 20000;
        Rec.Description := 'b';
        Rec.Insert();
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99890 "RVQ B Temp Plain"
{
    PageType = List;
    SourceTable = "RVQ B";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } } }

    trigger OnOpenPage()
    begin
        Rec."Line No." := 10000;
        Rec.Description := 'a';
        Rec.Insert();
        Rec."Line No." := 20000;
        Rec.Description := 'b';
        Rec.Insert();
        Rec.FindFirst();
    end;
}

page 99891 "RVQ B Temp Card"
{
    PageType = Card;
    SourceTable = "RVQ B";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
        Rec."Line No." := 10000;
        Rec.Description := 'a';
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99894 "RVQ E Ext Part"
{
    PageType = ListPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } } }
}

pageextension 99980 "RVQ E Ext Part Ext" extends "RVQ E Ext Part"
{
    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('x.agcr(' + Rec.Description + ')');
    end;
}

page 99895 "RVQ E Page Part"
{
    PageType = ListPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.agcr(' + Rec.Description + ')');
    end;
}

page 99896 "RVQ E Both Part"
{
    PageType = ListPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.agcr(' + Rec.Description + ')');
    end;
}

pageextension 99982 "RVQ E Both Part Ext" extends "RVQ E Both Part"
{
    var
        XLog: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        XLog.Add('x.agcr(' + Rec.Description + ')');
    end;
}

page 99897 "RVQ E Ext CPart"
{
    PageType = CardPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } }
}

pageextension 99983 "RVQ E Ext CPart Ext" extends "RVQ E Ext CPart"
{
    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('x.agcr(' + Rec.Description + ')');
    end;
}

page 99898 "RVQ E Host Ext"
{
    PageType = Card;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            part(Sub; "RVQ E Ext Part") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('h.agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99899 "RVQ E Host Page"
{
    PageType = Card;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            part(Sub; "RVQ E Page Part") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('h.agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99900 "RVQ E Host Both"
{
    PageType = Card;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            part(Sub; "RVQ E Both Part") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('h.agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99901 "RVQ E Host CPart"
{
    PageType = Card;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            part(Sub; "RVQ E Ext CPart") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('h.agcr(' + Format(Rec."Line No.") + ')');
    end;
}

page 99902 "RVQ F Page CPart"
{
    PageType = CardPart;
    SourceTable = "RVQ Sub";
    ApplicationArea = All;
    layout { area(Content) { field(Seq; Rec.Seq) { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.agcr(' + Rec.Description + ')');
    end;
}

page 99903 "RVQ F Host PCPart"
{
    PageType = Card;
    SourceTable = "RVQ B";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            part(Sub; "RVQ F Page CPart") { SubPageLink = "Line No." = field("Line No."); }
        }
    }

    var
        Log: Codeunit "RVQ Parts Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('h.agcr(' + Format(Rec."Line No.") + ')');
    end;
}
