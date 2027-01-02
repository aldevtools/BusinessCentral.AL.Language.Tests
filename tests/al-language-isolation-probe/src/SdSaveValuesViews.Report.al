namespace ALLanguage.IsolationProbe;

// Reports of "LT SD SVR View Tests" (V1, V2, V6, V7). Each data item logs the request page variable,
// its filter, sort key and direction.
report 57888 "LT SD SVR View V1"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR View Log";
        V: Text;
}

report 57889 "LT SD SVR View V2"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR View Log";
        V: Text;
}

report 57893 "LT SD SVR View V6"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
        dataitem(Item2; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + Item2.GetFilter(Name) + '|' + Item2.CurrentKey() + '|' + Format(Item2.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR View Log";
        V: Text;
}

report 57894 "LT SD SVR View V7"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            RequestFilterFields = Name;
            trigger OnPreDataItem()
            begin
                Log.Add('<' + V + '|' + Item.GetFilter(Name) + '|' + Item.CurrentKey() + '|' + Format(Item.Ascending()) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(VC; V) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR View Log";
        V: Text;
}
