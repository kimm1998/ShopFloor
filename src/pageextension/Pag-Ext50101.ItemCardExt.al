pageextension 50101 ItemCardExt extends "Item Card"
{
    layout
    {
        addafter(Item)
        {
            group(ShopFloor)
            {

                field("Output to License Plate"; Rec."Output to License Plate")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Output to License Plate field.', Comment = '%';
                }
                field("Raw Production"; Rec."Raw Production")
                {
                    ApplicationArea = all;
                    Visible = false;
                }
            }
        }
    }

    actions
    {

    }

    var
        myInt: Integer;
}