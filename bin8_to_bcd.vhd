library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- 8-bit binary to 3-digit BCD (0-255)

entity bin8_to_bcd is
    Port (
        BIN : in  std_logic_vector(7 downto 0);
        BCD : out std_logic_vector(11 downto 0)
    );
end bin8_to_bcd;

architecture Behavioral of bin8_to_bcd is
begin

    process(BIN)
        variable SHIFT : unsigned(19 downto 0);
    begin
        SHIFT := (others => '0');
        SHIFT(7 downto 0) := unsigned(BIN);

        for i in 0 to 7 loop
            -- add 3 to any BCD digit that is 5 or more, then shift left
            if SHIFT(11 downto 8) > 4 then
                SHIFT(11 downto 8) := SHIFT(11 downto 8) + 3;
            end if;
            if SHIFT(15 downto 12) > 4 then
                SHIFT(15 downto 12) := SHIFT(15 downto 12) + 3;
            end if;
            if SHIFT(19 downto 16) > 4 then
                SHIFT(19 downto 16) := SHIFT(19 downto 16) + 3;
            end if;

            SHIFT := shift_left(SHIFT, 1);
        end loop;

        BCD <= std_logic_vector(SHIFT(19 downto 8));   -- hundreds & tens & ones
    end process;

end Behavioral;
