codeunit 99952 "Repro Fig Store"
{
    var
        Figures: Dictionary of [Integer, Integer];

    procedure SetFigure(Line: Integer; Figure: Integer)
    begin
        Figures.Set(Line, Figure);
    end;

    procedure GetFigure(Line: Integer; var Figure: Integer): Boolean
    begin
        exit(Figures.Get(Line, Figure));
    end;
}
