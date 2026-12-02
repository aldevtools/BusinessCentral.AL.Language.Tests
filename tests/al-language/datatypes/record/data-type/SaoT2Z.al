// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the table extensions of "SAO T2 Id Name Vs File" (63001-63004 in SaoTables.al); see SaoOrderTests.al for the facts.

tableextension 63012 "SAO T2 A" extends "SAO T2 Id Name Vs File"
{
    fields
    {
        modify(Watched)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63012-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63012-after');
            end;
        }
        modify(Plain)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63012-before');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "SAO Log";
            begin
                Log.Add('63012-after');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-beforeInsert');
    end;

    trigger OnInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-insert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-afterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-beforeModify');
    end;

    trigger OnModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-modify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-afterModify');
    end;

    trigger OnBeforeDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-beforeDelete');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-delete');
    end;

    trigger OnAfterDelete()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-afterDelete');
    end;

    trigger OnBeforeRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-beforeRename');
    end;

    trigger OnRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-rename');
    end;

    trigger OnAfterRename()
    var
        Log: Codeunit "SAO Log";
    begin
        Log.Add('63012-afterRename');
    end;
}
