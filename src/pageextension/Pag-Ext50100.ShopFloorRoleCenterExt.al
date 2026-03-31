pageextension 50100 "Shop Floor Role Center Ext" extends "Order Processor Role Center"//to remove
{
    actions
    {
        addlast(Sections)
        {
            group(ShopFloor)
            {
                Caption = 'Shop Floor';
                action(ShopFloorTerminal)
                {
                    ApplicationArea = All;
                    Caption = 'Shop Floor Terminal';
                    Image = MachineCenter;
                    RunObject = Page "Shop Floor Role Center";
                    ToolTip = 'Open the shop floor terminal interface.';
                }
            }
        }
    }
}