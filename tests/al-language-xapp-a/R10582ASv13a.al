reportextension 74322 "RPT SV13 B A1" extends "RPT SV13 A2B2D1"
{
    dataset
    {
        add(Head)
        {
            column(A1Col; A1Value) { }
        }
        addlast(Head)
        {
            dataitem(A1Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(A1ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('A1:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('A1:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('A1:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('A1:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('A1:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('A1:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('A1:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(A1Field; A1FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'A1 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A1:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A1:rp close');
        end;
    }

    labels
    {
        A1Label = 'A1';
    }

    trigger OnPreReport()
    begin
        A1Value := 'A1';
        Log.Add('A1:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A1:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        A1Value: Text;
        A1FieldValue: Boolean;
}
