library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity Thermal_control is
    Generic (
	CLK_FREQ : positive := 100_000_000	--Basys 3 clock. Use a small value (e.g. 1000) in simulation
    );
    Port (
	t_CLK : in  std_logic;		--Inputs
	t_Sw_src: in std_logic;
	t_Sw_fan: in std_logic_vector(1 downto 0);
	t_Btn_up: in std_logic;
	t_Btn_down: in std_logic;
	t_in_Temp: in std_logic_vector(7 downto 0);
	t_in_SP: in std_logic_vector(7 downto 0);
	t_Led_heat: out std_logic;	--Outputs
	t_Led_cool: out std_logic;
	t_Led_level: out std_logic_vector(1 downto 0);
	t_out_Temp: out std_logic_vector(7 downto 0);
	t_out_SP: out std_logic_vector(7 downto 0)
    );
end Thermal_control;
architecture Behavioral of Thermal_control is
	signal Temp: unsigned(7 downto 0);
	signal SP: unsigned(7 downto 0);
	signal heating: std_logic;
	signal cooling: std_logic;
	signal fan_level: std_logic_vector(1 downto 0);

	--1 second tick (room changes 1 degree per tick)
	constant TICK_MAX: natural := CLK_FREQ - 1;
	signal tick_cnt: natural range 0 to TICK_MAX := 0;
	signal tick: std_logic := '0';

	--Button sampling (every ~10 ms) and one-pulse-per-press detection
	constant SAMPLE_MAX: natural := CLK_FREQ/100 - 1;
	signal sample_cnt: natural range 0 to SAMPLE_MAX := 0;
	signal up_prev: std_logic := '0';
	signal down_prev: std_logic := '0';
	signal up_pulse: std_logic := '0';
	signal down_pulse: std_logic := '0';
begin
   Temp<=unsigned(t_in_Temp);
   SP<=unsigned(t_in_SP);

   process (t_CLK)	--1 s tick + button debounce/edge detect
   begin
      if rising_edge(t_CLK) then
         if (tick_cnt = TICK_MAX) then
            tick_cnt<=0;
            tick<='1';
         else
            tick_cnt<=tick_cnt+1;
            tick<='0';
         end if;

         up_pulse<='0';
         down_pulse<='0';
         if (sample_cnt = SAMPLE_MAX) then
            sample_cnt<=0;
            up_prev<=t_Btn_up;
            down_prev<=t_Btn_down;
            if (t_Btn_up='1' and up_prev='0') then
               up_pulse<='1';
            end if;
            if (t_Btn_down='1' and down_prev='0') then
               down_pulse<='1';
            end if;
         else
            sample_cnt<=sample_cnt+1;
         end if;
      end if;
   end process;

   process (Temp, SP, t_Sw_src, up_pulse, down_pulse, tick)	--Changes Temp or SP, heats or cools the room
      variable Temp_n: unsigned(7 downto 0);
      variable SP_n: unsigned(7 downto 0);
   begin
      Temp_n := Temp;
      SP_n := SP;
      heating <= '0';
      cooling <= '0';

      if (Temp>=SP-1 and Temp<=SP+1) then	--Idle
         null;
      elsif (Temp<SP-1) then			--Heats room
         heating <= '1';
         if (tick='1') then
            Temp_n := Temp+1;
         end if;
      else					--Cools room (Temp>SP+1)
         cooling <= '1';
         if (tick='1') then
            Temp_n := Temp-1;
         end if;
      end if;

      if (t_Sw_src='0') then	--Specified Temperature (SP) control
         if (up_pulse='1') then
            if (SP<30) then		--Limit max SP to 30
               SP_n := SP+1;
            end if;
         elsif (down_pulse='1') then
            if (SP>16) then		--Limit min SP to 16
               SP_n := SP-1;
            end if;
         end if;
      else			--Actual Temperature (Temp) control
         if (up_pulse='1') then
            if (Temp<99) then	--Limit to what the 2-digit display can show
               Temp_n := Temp+1;
            end if;
         elsif (down_pulse='1') then
            if (Temp>0) then
               Temp_n := Temp-1;
            end if;
         end if;
      end if;

      t_out_Temp <= std_logic_vector(Temp_n);
      t_out_SP <= std_logic_vector(SP_n);
   end process;

   fan : entity work.Fan_control	--Fan control system
      port map (
         Sw_fan => t_Sw_fan,
         Led_level => fan_level
      );

   t_Led_heat <= heating;
   t_Led_cool <= cooling;
   t_Led_level <= fan_level when (heating='1' or cooling='1') else "00";
end Behavioral;
