// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: own objects 73415..73417; XRecViewPageKindObjects.al
// Fixtures of XRecViewPageKindTests.al: the list with control triggers and actions, and the page extensions of it and of the card.
// local object: the triggers of these pages and page extensions are what the tests measure.

page 73415 "XPV Kind List B"
{
    PageType = List;
    SourceTable = "XPV Kind Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(RefF; Rec.Ref)
                {
                    ApplicationArea = All;

                    trigger OnAfterLookup(Selected: RecordRef)
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('AL', XS, RS);
                        if Log.Hit('AL') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('AL*', XS, RS);
                        end;
                    end;
                }
                field(ML; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(MA; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(MD; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(BgOk)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Args: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    Args.Add('mode', 'ok');
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"XPV Kind Worker", Args);
                end;
            }
            action(BgFail)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Args: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    Args.Add('mode', 'fail');
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"XPV Kind Worker", Args);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('OO', XS, RS);
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('GR', XS, RS);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CR', XS, RS);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CL', XS, RS);
    end;
    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('BC', XS, RS);
        if Log.Hit('BC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('BC*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('BE', XS, RS);
        if Log.Hit('BE') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('BE*', XS, RS);
        end;
        IsHandled := true;
    end;
}
pageextension 73416 "XPV Kind Card B Ext" extends "XPV Kind Card B"
{
    layout
    {
        addlast(General)
        {
                field(XVAc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XVA', XS, RS);
                        if Log.Hit('XVA') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XVA*', XS, RS);
                        end;
                    end;
                }
                field(XLUc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XLU', XS, RS);
                        if Log.Hit('XLU') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XLU*', XS, RS);
                        end;
                        exit(false);
                    end;
                }
                field(XAEc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XAE', XS, RS);
                        if Log.Hit('XAE') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XAE*', XS, RS);
                        end;
                    end;
                }
                field(XDDc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XDD', XS, RS);
                        if Log.Hit('XDD') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XDD*', XS, RS);
                        end;
                    end;
                }
                field(XRef; Rec.Ref)
                {
                    ApplicationArea = All;

                    trigger OnAfterLookup(Selected: RecordRef)
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XAL', XS, RS);
                        if Log.Hit('XAL') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XAL*', XS, RS);
                        end;
                    end;
                }
        }
        modify(Nm)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XBV', XS, RS);
                if Log.Hit('XBV') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XBV*', XS, RS);
                end;
            end;
            trigger OnAfterValidate()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XAV', XS, RS);
                if Log.Hit('XAV') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XAV*', XS, RS);
                end;
            end;
        }
        modify(ML)
        {
            trigger OnLookup(var Text: Text): Boolean
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XML', XS, RS);
                if Log.Hit('XML') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XML*', XS, RS);
                end;
                exit(false);
            end;
        }
        modify(MA)
        {
            trigger OnAssistEdit()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMA', XS, RS);
                if Log.Hit('XMA') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMA*', XS, RS);
                end;
            end;
        }
        modify(MD)
        {
            trigger OnDrillDown()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMD', XS, RS);
                if Log.Hit('XMD') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMD*', XS, RS);
                end;
            end;
        }
        modify(RefF)
        {
            trigger OnAfterAfterLookup(Selected: RecordRef)
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMAL', XS, RS);
                if Log.Hit('XMAL') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMAL*', XS, RS);
                end;
            end;
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XGR', XS, RS);
        if Log.Hit('XGR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XGR*', XS, RS);
        end;
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XCR', XS, RS);
        if Log.Hit('XCR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XCR*', XS, RS);
        end;
    end;
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XNR', XS, RS);
        if Log.Hit('XNR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XNR*', XS, RS);
        end;
    end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XIR', XS, RS);
        if Log.Hit('XIR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XIR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XMR', XS, RS);
        if Log.Hit('XMR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XMR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XQC', XS, RS);
        if Log.Hit('XQC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XQC*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XCL', XS, RS);
        if Log.Hit('XCL') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XCL*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XBC', XS, RS);
        if Log.Hit('XBC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XBC*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XBE', XS, RS);
        if Log.Hit('XBE') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XBE*', XS, RS);
        end;
        IsHandled := true;
    end;
}
pageextension 73417 "XPV Kind List B Ext" extends "XPV Kind List B"
{
    layout
    {
        addlast(Lines)
        {
                field(XVAc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XVA', XS, RS);
                        if Log.Hit('XVA') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XVA*', XS, RS);
                        end;
                    end;
                }
                field(XLUc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XLU', XS, RS);
                        if Log.Hit('XLU') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XLU*', XS, RS);
                        end;
                        exit(false);
                    end;
                }
                field(XAEc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XAE', XS, RS);
                        if Log.Hit('XAE') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XAE*', XS, RS);
                        end;
                    end;
                }
                field(XDDc; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XDD', XS, RS);
                        if Log.Hit('XDD') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XDD*', XS, RS);
                        end;
                    end;
                }
                field(XRef; Rec.Ref)
                {
                    ApplicationArea = All;

                    trigger OnAfterLookup(Selected: RecordRef)
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('XAL', XS, RS);
                        if Log.Hit('XAL') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('XAL*', XS, RS);
                        end;
                    end;
                }
        }
        modify(Nm)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XBV', XS, RS);
                if Log.Hit('XBV') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XBV*', XS, RS);
                end;
            end;
            trigger OnAfterValidate()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XAV', XS, RS);
                if Log.Hit('XAV') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XAV*', XS, RS);
                end;
            end;
        }
        modify(ML)
        {
            trigger OnLookup(var Text: Text): Boolean
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XML', XS, RS);
                if Log.Hit('XML') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XML*', XS, RS);
                end;
                exit(false);
            end;
        }
        modify(MA)
        {
            trigger OnAssistEdit()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMA', XS, RS);
                if Log.Hit('XMA') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMA*', XS, RS);
                end;
            end;
        }
        modify(MD)
        {
            trigger OnDrillDown()
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMD', XS, RS);
                if Log.Hit('XMD') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMD*', XS, RS);
                end;
            end;
        }
        modify(RefF)
        {
            trigger OnAfterAfterLookup(Selected: RecordRef)
            var
                Log: Codeunit "XPV Kind Log";
                XS: Text;
                RS: Text;
            begin
                XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                Log.Add2('XMAL', XS, RS);
                if Log.Hit('XMAL') then begin
                    case Log.Act() of
                        'x:setrange':
                            xRec.SetRange(K, 'K');
                        'x:setkey':
                            xRec.SetCurrentKey(K);
                        'r:setrange':
                            Rec.SetRange(K, 'K');
                        'r:setkey':
                            Rec.SetCurrentKey(K);
                    end;
                    XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                    RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                    Log.Add2('XMAL*', XS, RS);
                end;
            end;
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XGR', XS, RS);
        if Log.Hit('XGR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XGR*', XS, RS);
        end;
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XCR', XS, RS);
        if Log.Hit('XCR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XCR*', XS, RS);
        end;
    end;
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XNR', XS, RS);
        if Log.Hit('XNR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XNR*', XS, RS);
        end;
    end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XIR', XS, RS);
        if Log.Hit('XIR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XIR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XMR', XS, RS);
        if Log.Hit('XMR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XMR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XQC', XS, RS);
        if Log.Hit('XQC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XQC*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XCL', XS, RS);
        if Log.Hit('XCL') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XCL*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XBC', XS, RS);
        if Log.Hit('XBC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XBC*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('XBE', XS, RS);
        if Log.Hit('XBE') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('XBE*', XS, RS);
        end;
        IsHandled := true;
    end;
}
