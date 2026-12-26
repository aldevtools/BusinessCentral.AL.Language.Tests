// Fixtures of NoSrcPartHostMatrix.al: one part without a SourceTable on hosts of eight page types.

page 59440 "LT SLH Matrix Part"
{
    PageType = ListPart;
    layout { area(Content) { field(V; Global) { ApplicationArea = All; } } }
    var
        Global: Text;
        Trace: Codeunit "LT SLH M Trace";
    trigger OnAfterGetRecord() begin Trace.Add('agr'); end;
    trigger OnAfterGetCurrRecord() begin Trace.Add('agcr'); end;
}

page 59441 "LT SLH M Doc"
{
    PageType = Document;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59442 "LT SLH M Card"
{
    PageType = Card;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59443 "LT SLH M Plus"
{
    PageType = ListPlus;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59444 "LT SLH M List"
{
    PageType = List;
    SourceTable = "LT SLH Head";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59445 "LT SLH M Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT SLH Head";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59446 "LT SLH M Nav"
{
    PageType = NavigatePage;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59447 "LT SLH M Dlg"
{
    PageType = StandardDialog;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59448 "LT SLH M NoType"
{
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

codeunit 59442 "LT SLH M Trace"
{
    SingleInstance = true;
    var T: Text;
    procedure Reset() begin T := ''; end;
    procedure Add(S: Text) begin T += S + ';'; end;
    procedure Get(): Text begin exit(T); end;
}

codeunit 59441 "LT SLH Arm"
{
    SingleInstance = true;
    var Armed: Boolean;
    procedure Arm() begin Armed := true; end;
    procedure Fire() Result: Boolean begin Result := Armed; Armed := false; end;
}

table 59440 "LT SLH Line"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Head No."; Integer) { } field(2; "Line No."; Integer) { } }
    keys { key(PK; "Head No.", "Line No.") { Clustered = true; } }
}

page 59449 "LT SLH M Opened"
{
    PageType = Card;
    layout { area(Content) { part(Lines; "LT SLH Matrix Part") { ApplicationArea = All; } } }
}

page 59450 "LT SLH M Opening Lines"
{
    PageType = ListPart;
    SourceTable = "LT SLH Line";
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord()
    var
        Arm: Codeunit "LT SLH Arm";
        Trace: Codeunit "LT SLH M Trace";
        Opened: TestPage "LT SLH M Opened";
    begin
        if not Arm.Fire() then
            exit;
        Trace.Add('open[');
        Opened.OpenView();
        Opened.Close();
        Trace.Add(']');
    end;
}

page 59451 "LT SLH M Opening Host"
{
    PageType = Document;
    SourceTable = "LT SLH Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "LT SLH M Opening Lines") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); } } }
}
