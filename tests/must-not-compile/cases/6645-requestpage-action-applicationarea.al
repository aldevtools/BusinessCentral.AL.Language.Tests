// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// al-runner issue 12957: the same in the request page of a report, an XMLport and a report extension.
report 50000 "MNC AA Report"
{
    ProcessingOnly = true;

    requestpage
    {
        actions
        {
        area(Processing)
        {
            ApplicationArea = All;
            group(G1)
            {
                ApplicationArea = All;
                action(A1) { trigger OnAction() begin end; }
            }
            separator(S1) { ApplicationArea = All; }
        }
        area(Promoted)
        {
            actionref(R1; A1) { ApplicationArea = All; }
        }
        }
    }
}

xmlport 50000 "MNC AA XmlPort"
{
    schema
    {
        textelement(Root) { }
    }

    requestpage
    {
        actions
        {
        area(Processing)
        {
            ApplicationArea = All;
            group(G1)
            {
                ApplicationArea = All;
                action(A1) { trigger OnAction() begin end; }
            }
            separator(S1) { ApplicationArea = All; }
        }
        area(Promoted)
        {
            actionref(R1; A1) { ApplicationArea = All; }
        }
        }
    }
}

report 50001 "MNC AA Base Report"
{
    ProcessingOnly = true;

    requestpage
    {
        actions
        {
            area(Processing) { }
        }
    }
}

reportextension 50000 "MNC AA Report Ext" extends "MNC AA Base Report"
{
    requestpage
    {
        actions
        {
            addlast(Processing)
            {
                group(NG) { ApplicationArea = All; }
            }
        }
    }
}
