reportextension 74262 "RPT SV07 D D2" extends "RPT SV07 B1D2F1"
{
    dataset
    {
        add(Head)
        {
            column(D2Col; D2Value) { }
        }
        addlast(Head)
        {
            dataitem(D2Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(D2ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('D2:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D2:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('D2:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('D2:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('D2:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('D2:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('D2:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(D2Field; D2FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'D2 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('D2:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('D2:rp close');
        end;
    }

    labels
    {
        D2Label = 'D2';
    }

    trigger OnPreReport()
    begin
        D2Value := 'D2';
        Log.Add('D2:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('D2:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        D2Value: Text;
        D2FieldValue: Boolean;
}
