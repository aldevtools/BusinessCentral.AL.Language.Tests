// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); enums 69150-69151, enumextension 69150, reports 69150-69151, test codeunit 69150
// Probe: al-runner issue 12433. A text of spaces typed into an Enum control on a request page, bound to a variable, where one
// member has the caption ' '.
// BC versions: 27, 28, 29

// local object: the blank member is first and the enum is extensible, as on the reported report
enum 69150 "LT RqBlank Ext"
{
    Extensible = true;

    value(0; " ") { Caption = ' '; }
    value(1; First) { Caption = 'First'; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: an extension that adds a member to the enum above
enumextension 69150 "LT RqBlank More" extends "LT RqBlank Ext"
{
    value(69150; Third) { Caption = 'Third'; }
}

// local object: the blank member is not the first one
enum 69151 "LT RqBlank Mid"
{
    Extensible = true;

    value(0; First) { Caption = 'First'; }
    value(1; " ") { Caption = ' '; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: request page controls over variables
report 69150 "LT RqBlank Report"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Plain; PlainVar) { ApplicationArea = All; }
                field(Checked; CheckedVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Validations += 1;
                    end;
                }
                field(Mid; MidVar) { ApplicationArea = All; }
                field(Local; LocalVar) { ApplicationArea = All; }
                field(Count; Validations) { ApplicationArea = All; }
            }
        }

        var
            LocalVar: Enum "LT RqBlank Ext";
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
        CheckedVar: Enum "LT RqBlank Ext";
        MidVar: Enum "LT RqBlank Mid";
        Validations: Integer;

    trigger OnPreReport()
    begin
        Message('%1|%2|%3|%4', PlainVar.AsInteger(), CheckedVar.AsInteger(), MidVar.AsInteger(), Validations);
    end;
}

// local object: the same control on the request page of a report that is not processing only
report 69151 "LT RqBlank Dataset Report"
{
    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(NumberValue; Number) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Plain; PlainVar) { ApplicationArea = All; }
            }
        }
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
}

codeunit 69150 "LT RqBlank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mode: Text;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceIntoAControlStillAtItsStartValue()
    begin
        Run('start');
    end;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceAfterAnotherMember()
    begin
        Run('changed');
    end;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TwoSpacesAfterAnotherMember()
    begin
        Run('two');
    end;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceFromATextAndAVariantVariable()
    begin
        Run('variables');
    end;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure EmptyTextAfterAnotherMember()
    begin
        Run('empty');
    end;

    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceThroughAReportVariableRunModal()
    var
        Choices: Report "LT RqBlank Report";
    begin
        Clear(Observer);
        Mode := 'changed';
        Choices.RunModal();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SpaceThroughRunRequestPage()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Mode := 'changed';
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Report");
        Observer.Observe('returned', Parameters);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure SpaceOnTheRequestPageOfADatasetReport()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Dataset Report");
        Observer.Observe('returned', Parameters);
        Observer.Finish();
    end;

    local procedure Run(NewMode: Text)
    begin
        Clear(Observer);
        Mode := NewMode;
        Report.Run(Report::"LT RqBlank Report");
        Observer.Finish();
    end;

    [RequestPageHandler]
    procedure Handler(var Page: TestRequestPage "LT RqBlank Report")
    var
        Spaces: Text;
        Boxed: Variant;
    begin
        if Mode <> 'start' then begin
            Page.Plain.SetValue('First');
            Page.Checked.SetValue('First');
            Page.Mid.SetValue('Second');
            Page.Local.SetValue('First');
        end;
        Observer.Observe('before', All(Page));
        case Mode of
            'start', 'changed':
                Spaces := ' ';
            'two':
                Spaces := '  ';
            'variables':
                Spaces := ' ';
            'empty':
                Spaces := '';
        end;
        if Mode = 'variables' then begin
            Boxed := Spaces;
            Note('Plain', TrySet(Page, 'Plain', Spaces));
            Note('Checked', TrySetBoxed(Page, Boxed));
        end else begin
            if Mode = 'changed' then
                Note('Plain', TrySetLiteral(Page))
            else
                Note('Plain', TrySet(Page, 'Plain', Spaces));
            Note('Checked', TrySet(Page, 'Checked', Spaces));
            Note('Mid', TrySet(Page, 'Mid', Spaces));
            Note('Local', TrySet(Page, 'Local', Spaces));
        end;
        Observer.Observe('after', All(Page));
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetHandler(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue('First');
        Observer.Observe('before', '[' + Page.Plain.Value() + ']');
        if TrySetDataset(Page) then
            Observer.Observe('Plain', 'ok')
        else
            Observer.ObserveError('Plain');
        Observer.Observe('after', '[' + Page.Plain.Value() + ']');
        Page.OK().Invoke();
    end;

    [MessageHandler]
    procedure Reads(Message: Text[1024])
    begin
        Observer.Observe('report reads', Message);
    end;

    [TryFunction]
    local procedure TrySet(var Page: TestRequestPage "LT RqBlank Report"; Control: Text; Input: Text)
    begin
        case Control of
            'Plain':
                Page.Plain.SetValue(Input);
            'Checked':
                Page.Checked.SetValue(Input);
            'Mid':
                Page.Mid.SetValue(Input);
            'Local':
                Page.Local.SetValue(Input);
        end;
    end;

    [TryFunction]
    local procedure TrySetLiteral(var Page: TestRequestPage "LT RqBlank Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    [TryFunction]
    local procedure TrySetDataset(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    [TryFunction]
    local procedure TrySetBoxed(var Page: TestRequestPage "LT RqBlank Report"; Input: Variant)
    begin
        Page.Checked.SetValue(Input);
    end;

    local procedure Note(Control: Text; Done: Boolean)
    begin
        if Done then
            Observer.Observe(Control, 'ok')
        else
            Observer.ObserveError(Control);
    end;

    local procedure All(var Page: TestRequestPage "LT RqBlank Report"): Text
    begin
        exit('[' + Page.Plain.Value() + '][' + Page.Checked.Value() + '][' + Page.Mid.Value() + '][' + Page.Local.Value() + '] ' + Page.Count.Value());
    end;
}
