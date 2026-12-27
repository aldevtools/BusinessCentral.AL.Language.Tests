// Fixtures of the request page matrix of a report extension (al-runner issue 10580), app B: an extension of the report of app A, and a subscriber.

reportextension 88237 "LT ERQ XA ExtB" extends "LT ERQ XA Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('b BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(ExtBOpts)
                {
                    field(ExtBCtl; ExtValB)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('b validate ' + Format(ExtValB));
                            Touch('Valid');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('b aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Read('b open');
            OpenedB := true;
            Touch('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('b queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('b:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('b close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('b PreReport');
    end;

    procedure SetExtBValue(NewVal: Integer)
    begin
        ExtValB := NewVal;
        ExplicitB := true;
        Log.Add('b set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(OpenedB) + ' ext=' + Format(ExtValB) + ' explicit=' + Format(ExplicitB) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ XA Row";
    begin
        if Log.IsOn('b:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('b:commit' + Where) then
            Commit();
        if Log.IsOn('b:err' + Where) then
            Error('b error in ' + Where);
    end;

    protected var
        ExtValB: Integer;
        LkValB: Text[30];
        AsValB: Text[30];
        DdValB: Text[30];
        OpenedB: Boolean;
        ExplicitB: Boolean;

    var
        Log: Codeunit "LT ERQ XA Log";
}

codeunit 88238 "LT ERQ XB Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT ERQ XA Caller", 'OnBeforeRun', '', false, false)]
    local procedure OnBeforeRunSub(var Rep: Report "LT ERQ XA Base")
    begin
        Log.Add('sub b OnBeforeRun');
        if Log.IsOn('sub:b') then
            Rep.SetExtBValue(22);
    end;

    var
        Log: Codeunit "LT ERQ XA Log";
}
