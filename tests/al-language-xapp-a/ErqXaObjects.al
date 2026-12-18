table 88235 "LT ERQ XA Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

// Fixtures of the request page matrix of a report extension (al-runner issue 10580), app A: the log, a base report, an extension of it in this app,
// and a caller that raises an event with the report variable by var.
// singleinstance-shared-on-purpose: the log is one session-wide record that the reports and extensions write to; every test clears it (Reset in its setup) before it runs, so no test reads what another test codeunit left.
codeunit 88231 "LT ERQ XA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Flags: Dictionary of [Text, Boolean];

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure Flag(Name: Text; Value: Boolean)
    begin
        Flags.Set(Name, Value);
    end;

    procedure IsOn(Name: Text): Boolean
    begin
        if Flags.ContainsKey(Name) then
            exit(Flags.Get(Name));
        exit(false);
    end;

    procedure Reset()
    begin
        Entries := '';
        Clear(Flags);
    end;
}


report 88232 "LT ERQ XA Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowItem; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                Log.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base Row ' + Format(RowItem.Number));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('base validate ' + Format(BaseVal));
                        end;
                    }
                }
            }
        }

        actions
        {
            area(Processing)
            {
                action(BaseAct)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Log.Add('base action');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('base queryclose ' + Format(CloseAction));
            exit(not Log.IsOn('base:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Log.Add('base close base=' + Format(BaseVal));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('base PreReport base=' + Format(BaseVal));
    end;

    trigger OnPostReport()
    begin
        Log.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;

    var
        Log: Codeunit "LT ERQ XA Log";
}

reportextension 88233 "LT ERQ XA ExtA" extends "LT ERQ XA Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('a BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(ExtAOpts)
                {
                    field(ExtACtl; ExtValA)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('a validate ' + Format(ExtValA));
                            Touch('Valid');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('a aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Read('a open');
            OpenedA := true;
            Touch('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('a queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('a:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('a close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('a PreReport');
    end;

    procedure SetExtAValue(NewVal: Integer)
    begin
        ExtValA := NewVal;
        ExplicitA := true;
        Log.Add('a set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(OpenedA) + ' ext=' + Format(ExtValA) + ' explicit=' + Format(ExplicitA) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ XA Row";
    begin
        if Log.IsOn('a:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('a:commit' + Where) then
            Commit();
        if Log.IsOn('a:err' + Where) then
            Error('a error in ' + Where);
    end;

    protected var
        ExtValA: Integer;
        LkValA: Text[30];
        AsValA: Text[30];
        DdValA: Text[30];
        OpenedA: Boolean;
        ExplicitA: Boolean;

    var
        Log: Codeunit "LT ERQ XA Log";
}

codeunit 88234 "LT ERQ XA Caller"
{
    procedure RunWithEvent()
    var
        Rep: Report "LT ERQ XA Base";
    begin
        OnBeforeRun(Rep);
        Rep.RunModal();
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeRun(var Rep: Report "LT ERQ XA Base")
    begin
    end;
}
