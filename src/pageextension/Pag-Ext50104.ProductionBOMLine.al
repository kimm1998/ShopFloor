pageextension 50104 ProductionBOMLineExt extends "Production BOM Lines"
{
    layout
    {
        addafter("Routing Link Code")
        {
            field("Main COmponent"; Rec."Main COmponent")
            {
                ApplicationArea = all;
                Caption = 'Main Component';
            }
        }
    }

    actions
    {

    }

    var
        myInt: Integer;
}