report 62224 "LT PQ Case"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(gPlain; gPlain) { ApplicationArea = All; }
                    field(gCaption; gCaption) { ApplicationArea = All; Caption = 'Cap'; }
                    field(gVisible; gVisible) { ApplicationArea = All; Visible = true; }
                    field(gLookup; gLookup)
                    {
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                        end;
                    }
                    field(rPlain; R.Plain) { ApplicationArea = All; }
                    field(rEditable; R.Editable) { ApplicationArea = All; Editable = true; }
                    field(rModify; R.Modified) { ApplicationArea = All; }
                    field(aPlain; a[1]) { ApplicationArea = All; }
                    field(aToolTip; a[2]) { ApplicationArea = All; ToolTip = 'tip'; }
                    field(aModify; a[3]) { ApplicationArea = All; }
                    field(sPlain; sPlain) { ApplicationArea = All; }
                    field(sCaption; sCaption) { ApplicationArea = All; Caption = 'Cap'; }
                    field(sEditable; sEditable) { ApplicationArea = All; Editable = true; }
                    field(sToolTip; sToolTip) { ApplicationArea = All; ToolTip = 'tip'; }
                    field(sModify; sModify) { ApplicationArea = All; }
                    field(sLookup; sLookup)
                    {
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            gPlain := 'ABC';
            gCaption := 'ABC';
            gVisible := 'ABC';
            gLookup := 'ABC';
            R.Plain := 'ABC';
            R.Editable := 'ABC';
            R.Modified := 'ABC';
            a[1] := 'ABC';
            a[2] := 'ABC';
            a[3] := 'ABC';
            sPlain := 'ABC';
            sCaption := 'ABC';
            sEditable := 'ABC';
            sToolTip := 'ABC';
            sModify := 'ABC';
            sLookup := 'ABC';
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            case L.Which() of
                4:
                    L.Add('var ' + sPlain);
                12:
                    L.Add('var ' + sCaption);
                13:
                    L.Add('var ' + sEditable);
                14:
                    L.Add('var ' + sToolTip);
                15:
                    L.Add('var ' + sModify);
                16:
                    L.Add('var ' + sLookup);
            end;
        end;

        var
            sPlain: Code[10];
            sCaption: Code[10];
            sEditable: Code[10];
            sToolTip: Code[10];
            sModify: Code[10];
            sLookup: Code[10];
    }

    var
        R: Record "LT PQ Codes";
        L: Codeunit "LT PQ Log";
        a: array[3] of Code[10];
        gPlain: Code[10];
        gCaption: Code[10];
        gVisible: Code[10];
        gLookup: Code[10];

    trigger OnPreReport()
    begin
        case L.Which() of
            1:
                L.Add('var ' + gPlain);
            2:
                L.Add('var ' + R.Plain);
            3:
                L.Add('var ' + a[1]);
            6:
                L.Add('var ' + gCaption);
            7:
                L.Add('var ' + R.Editable);
            8:
                L.Add('var ' + a[2]);
            9:
                L.Add('var ' + R.Modified);
            10:
                L.Add('var ' + a[3]);
            11:
                L.Add('var ' + gLookup);
            17:
                L.Add('var ' + gVisible);
        end;
    end;
}

reportextension 62224 "LT PQ Case X" extends "LT PQ Case"
{
    requestpage
    {
        layout
        {
            modify(rModify)
            {
                trigger OnAfterValidate()
                begin
                end;
            }
            modify(sModify)
            {
                trigger OnAfterValidate()
                begin
                end;
            }
            modify(aModify)
            {
                ToolTip = 'modded';
            }
            addlast(Content)
            {
                group(XG)
                {
                    field(xPlain; xPlain) { ApplicationArea = All; }
                    field(xToolTip; xToolTip) { ApplicationArea = All; ToolTip = 'tip'; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            xPlain := 'ABC';
            xToolTip := 'ABC';
        end;
    }

    var
        LX: Codeunit "LT PQ Log";
        xPlain: Code[10];
        xToolTip: Code[10];

    trigger OnPreReport()
    begin
        case LX.Which() of
            5:
                LX.Add('var ' + xPlain);
            18:
                LX.Add('var ' + xToolTip);
        end;
    end;
}
