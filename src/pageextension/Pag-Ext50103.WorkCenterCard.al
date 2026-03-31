pageextension 50103 WorkCenterCard extends "Work Center Card"
{
    layout
    {
        addlast(General)
        {

            field("Scan Required"; Rec."Scan Required")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Scan Required field.', Comment = '%';
            }
            field("Assembly Work Center"; Rec."Assembly Work Center")
            {
                ApplicationArea = all;
                Visible = false;
            }
        }
    }

    actions
    {

    }

    var
        myInt: Integer;
}