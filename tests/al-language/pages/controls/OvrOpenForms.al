// Fixtures for "OVR Open Forms Tests": a related table, a list page with a TableRelation and an expression control,
// a page extension that adds controls to a list, and a page whose actions open the card page.
table 60801 "OVR Rel"
{
    DataClassification = SystemMetadata;
    LookupPageId = "OVR Rel List";
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

page 60823 "OVR Rel List"
{
    PageType = List;
    SourceTable = "OVR Rel";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

page 60824 "OVR XList"
{
    PageType = List;
    SourceTable = "OVR Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(FR; Rec.FR)
                {
                    ApplicationArea = All;
                    TableRelation = "OVR Rel"."No.";
                    trigger OnValidate()
                    begin
                        Ctl.Log('c:Rel=' + Format(Rec.FR));
                        case Ctl.Pick('c') of
                            3:
                                Rec.FR := '';
                            2:
                                Rec.FR := 'R2';
                        end;
                    end;
                }
                field(EX; GE + 0)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Ctl.Log('c:E=' + Format(GE));
                        case Ctl.Pick('c') of
                            3:
                                GE := 0;
                            2:
                                GE := 7;
                        end;
                    end;
                }
            }
        }
    }

    var
        Ctl: Codeunit "OVR Ctl";
        GE: Integer;
}

pageextension 60802 "OVR List Add" extends "OVR List"
{
    layout
    {
        addlast(R)
        {
            field(XVar; GX)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Ctl.Log('c:XVar=' + Format(GX));
                    case Ctl.Pick('c') of
                        3:
                            GX := 0;
                        2:
                            GX := 7;
                    end;
                end;
            }
            field(XFld; Rec.FL)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Ctl.Log('c:XFld=' + Format(Rec.FL));
                    case Ctl.Pick('c') of
                        3:
                            Rec.FL := 0;
                        2:
                            Rec.FL := 7;
                    end;
                end;
            }
        }
    }

    var
        Ctl: Codeunit "OVR Ctl";
        GX: Integer;
}

page 60826 "OVR Launch"
{
    PageType = Card;
    ApplicationArea = All;
    actions
    {
        area(Processing)
        {
            action(ObjCard)
            {
                ApplicationArea = All;
                RunObject = page "OVR Card";
            }
            action(ObjList)
            {
                ApplicationArea = All;
                RunObject = page "OVR List";
            }
            action(CodeList)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Page.Run(Page::"OVR List");
                end;
            }
        }
    }
}
