reportextension 74323 "RPT SV13 A A2" extends "RPT SV13 A2B2D1"
{
    dataset
    {
        add(Head)
        {
            column(A2Col; A2Value) { }
        }
        addlast(Head)
        {
            dataitem(A2Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(A2ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('A2:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('A2:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('A2:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('A2:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('A2:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('A2:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('A2:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(A2Field; A2FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'A2 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A2:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A2:rp close');
        end;
    }

    labels
    {
        A2Label = 'A2';
    }

    trigger OnPreReport()
    begin
        A2Value := 'A2';
        Log.Add('A2:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A2:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        A2Value: Text;
        A2FieldValue: Boolean;
}
