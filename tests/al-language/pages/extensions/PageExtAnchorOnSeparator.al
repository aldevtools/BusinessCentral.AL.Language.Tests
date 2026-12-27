// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own codeunit 76528 (log), page 76529, page extension 76530, test codeunit 76531;
//   table 76523 "TFQ Row" (format-evaluate/tablefilter-neutral/TableFilterBlankAndQuoted.al) as the source table.
// Probe: al-runner issue 9625 (assumption pageext-anchor-on-separator), readings first taken by SShadowS on BC 28.4. A page
//   extension's addafter on a separator in area(Processing) and addbefore on a separator inside a group of the base page: the
//   added actions are TestPage members, Visible and Enabled, and run on Invoke; the base page's own actions around them still run.
// Facts: see the Expect lines; written against BC 27.5, 28.5 and 29.0 as a standalone app first, then this case.
// BC versions: 27 - 29

codeunit 76528 "PAS Log"
{
    SingleInstance = true;

    var
        Trail: Text;

    procedure Add(Entry: Text)
    begin
        Trail += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Trail;
        Trail := '';
        exit(Result);
    end;
}

page 76529 "PAS Sep List"
{
    PageType = List;
    SourceTable = "TFQ Row";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(First) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('First'); end; }
            separator(TopSep) { }
            action(Second) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('Second'); end; }
            group(Grp)
            {
                action(InGrp1) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('InGrp1'); end; }
                separator(GrpSep) { }
                action(InGrp2) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('InGrp2'); end; }
            }
        }
    }
}

pageextension 76530 "PAS Sep Ext" extends "PAS Sep List"
{
    actions
    {
        addafter(TopSep)
        {
            action(AfterTopSep) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('AfterTopSep'); end; }
        }
        addbefore(GrpSep)
        {
            action(BeforeGrpSep) { ApplicationArea = All; trigger OnAction() var Log: Codeunit "PAS Log"; begin Log.Add('BeforeGrpSep'); end; }
        }
    }
}

codeunit 76531 "PAS Anchor Separator Tests"
{
    Subtype = Test;

    [Test]
    procedure PageExt_AnchorOnSeparator_ActionsRun()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PAS Log";
        TP: TestPage "PAS Sep List";
    begin
        Log.Take();
        TP.OpenView();
        Observer.Observe('after_top_sep_visible', Format(TP.AfterTopSep.Visible()));
        Observer.Observe('after_top_sep_enabled', Format(TP.AfterTopSep.Enabled()));
        Observer.Observe('before_grp_sep_visible', Format(TP.BeforeGrpSep.Visible()));
        Observer.Observe('before_grp_sep_enabled', Format(TP.BeforeGrpSep.Enabled()));
        TP.AfterTopSep.Invoke();
        TP.BeforeGrpSep.Invoke();
        TP.First.Invoke();
        TP.Second.Invoke();
        TP.InGrp1.Invoke();
        TP.InGrp2.Invoke();
        TP.Close();
        Observer.Observe('trail', Log.Take());
        Observer.Expect('after_top_sep_visible', 'Yes');
        Observer.Expect('after_top_sep_enabled', 'Yes');
        Observer.Expect('before_grp_sep_visible', 'Yes');
        Observer.Expect('before_grp_sep_enabled', 'Yes');
        Observer.Expect('trail', 'AfterTopSep;BeforeGrpSep;First;Second;InGrp1;InGrp2;');
        Observer.Verify();
    end;
}
