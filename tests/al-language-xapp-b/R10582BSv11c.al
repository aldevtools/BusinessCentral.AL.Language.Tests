reportextension 74303 "RPT SV11 H B2" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(B2Col; B2Value) { }
        }
        addlast(Head)
        {
            dataitem(B2Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(B2ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('B2:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B2:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('B2:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('B2:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('B2:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('B2:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('B2:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(B2Field; B2FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'B2 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B2:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B2:rp close');
        end;
    }

    labels
    {
        B2Label = 'B2';
    }

    trigger OnPreReport()
    begin
        B2Value := 'B2';
        Log.Add('B2:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B2:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        B2Value: Text;
        B2FieldValue: Boolean;
}
