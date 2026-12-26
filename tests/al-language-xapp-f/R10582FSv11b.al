reportextension 74306 "RPT SV11 D F1" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(F1Col; F1Value) { }
        }
        addlast(Head)
        {
            dataitem(F1Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(F1ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('F1:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('F1:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('F1:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('F1:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('F1:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('F1:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('F1:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(F1Field; F1FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'F1 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('F1:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('F1:rp close');
        end;
    }

    labels
    {
        F1Label = 'F1';
    }

    trigger OnPreReport()
    begin
        F1Value := 'F1';
        Log.Add('F1:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('F1:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        F1Value: Text;
        F1FieldValue: Boolean;
}
