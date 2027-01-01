// Fixtures of "LT ORZ Tests" (79900) with a Blob field in the source: a modal temporary Worksheet and three Lists
// (OnAfterGetRecord alone, with OnNewRecord, with OnAfterGetCurrRecord). `b=` is the Blob of Rec in the action.

page 79902 "LT ORZ SheetB"
{
    PageType = Worksheet;
    SourceTable = "LT ORZ LineB";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Stream: OutStream;
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        if Log.IsOn('BLOB') then begin
                            Rec.Data.CreateOutStream(Stream);
                            Stream.WriteText('new');
                        end;
                        Rec.SetFilter(Tag, Log.FilterExpr());
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Stream: InStream;
                    Content: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                    Rec.Data.CreateInStream(Stream);
                    Stream.ReadText(Content);
                    Log.Add('b=' + Content);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    procedure Share(var TempLine: Record "LT ORZ LineB" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79903 "LT ORZ ListB"
{
    PageType = List;
    SourceTable = "LT ORZ LineB";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Stream: OutStream;
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        if Log.IsOn('BLOB') then begin
                            Rec.Data.CreateOutStream(Stream);
                            Stream.WriteText('new');
                        end;
                        Rec.SetFilter(Tag, Log.FilterExpr());
                        if Log.IsOn('SAVE') then
                            CurrPage.SaveRecord();
                        CurrPage.Update(Log.IsOn('UPDATE'));
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Stream: InStream;
                    Content: Text;
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                    Rec.Data.CreateInStream(Stream);
                    Stream.ReadText(Content);
                    Log.Add('b=' + Content);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.IsOn('EDIT') then
            CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79904 "LT ORZ ListBN"
{
    PageType = List;
    SourceTable = "LT ORZ LineB";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        Rec.SetFilter(Tag, Log.FilterExpr());
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79905 "LT ORZ ListBC"
{
    PageType = List;
    SourceTable = "LT ORZ LineB";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        Rec.SetFilter(Tag, Log.FilterExpr());
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
    end;
}
