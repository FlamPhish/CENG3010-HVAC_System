

-- Port mapping 

--   clk	       w5
--   an[0..3]          U2, U4, V4, W4
--   seg[0..6]         W7, W6, U8, V8, U5, V5, U7
--   dp                V7

----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd_to_7seg is
    port (
        bcd   : in  std_logic_vector(3 downto 0);
        blank : in  std_logic := '0';                      
        seg   : out std_logic_vector(6 downto 0)
    );
end entity;

architecture rtl of bcd_to_7seg is
begin
    process(bcd, blank)
    begin
        if blank = '1' then
            seg <= "1111111";
        else
            case bcd is
                when "0000" => seg <= "1000000"; -- 0
                when "0001" => seg <= "1111001"; -- 1
                when "0010" => seg <= "0100100"; -- 2
                when "0011" => seg <= "0110000"; -- 3
                when "0100" => seg <= "0011001"; -- 4
                when "0101" => seg <= "0010010"; -- 5
                when "0110" => seg <= "0000010"; -- 6
                when "0111" => seg <= "1111000"; -- 7
                when "1000" => seg <= "0000000"; -- 8
                when "1001" => seg <= "0010000"; -- 9
                when others => seg <= "1111111"; -- blank
            end case;
        end if;
    end process;
end architecture;


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity display_4digit is
    generic (
        CLK_FREQ : positive := 100_000_000; 
        SCAN_HZ     : positive := 1000          
    );
    port (
        clk      : in  std_logic;
        digits   : in  std_logic_vector(15 downto 0);        
        blank_lz : in  std_logic := '0';                      
        dp_in    : in  std_logic_vector(3 downto 0) := "0000"; -- '1' = decimal point on
        an       : out std_logic_vector(3 downto 0);
        seg      : out std_logic_vector(6 downto 0);
        dp       : out std_logic
    );
end entity;

architecture rtl of display_4digit is
    constant SCAN_MAX : natural := (CLK_FREQ / SCAN_HZ) - 1;  

    signal scan_cnt  : natural range 0 to SCAN_MAX := 0;
    signal sel       : unsigned(1 downto 0) := (others => '0');  -- which digit is active

    signal digit_bcd : std_logic_vector(3 downto 0);
    signal blank_i   : std_logic;
begin

    process(clk) -- moves metween digits
    begin
        if rising_edge(clk) then
            if scan_cnt = SCAN_MAX then
                scan_cnt <= 0;
                sel      <= sel + 1;   
            else
                scan_cnt <= scan_cnt + 1; -- wraps around automaticaly
            end if;
        end if;
    end process;

    process(sel, digits, blank_lz, dp_in)
    begin
        -- defaults
        an        <= "1111";
        digit_bcd <= "0000";
        blank_i   <= '0';
        dp        <= '1';

        case sel is
            when "00" =>                                   
                an        <= "1110";
                digit_bcd <= digits(3 downto 0);
                dp        <= not dp_in(0);
            when "01" =>                                   -- tens
                an        <= "1101";
                digit_bcd <= digits(7 downto 4);
                dp        <= not dp_in(1);
                if blank_lz = '1' and digits(15 downto 4) = x"000" then
                    blank_i <= '1';
                end if;
            when "10" =>                                   -- hundreds
                an        <= "1011";
                digit_bcd <= digits(11 downto 8);
                dp        <= not dp_in(2);
                if blank_lz = '1' and digits(15 downto 8) = x"00" then
                    blank_i <= '1';
                end if;
            when others =>                                 -- thousands
                an        <= "0111";
                digit_bcd <= digits(15 downto 12);
                dp        <= not dp_in(3);
                if blank_lz = '1' and digits(15 downto 12) = x"0" then
                    blank_i <= '1';
                end if;
        end case;
    end process;

    -- decoder
    decoder : entity work.bcd_to_7seg
        port map (
            bcd   => digit_bcd,
            blank => blank_i,
            seg   => seg
        );

end architecture;


