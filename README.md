# Monte Carlo simulation for the Crazy Mountain 100

Run simulations to calculate your odds of getting into the lottery. See my
[Hardrock](https://github.com/bdlangton/monte-carlo-for-hardrock),
[Western States](https://github.com/bdlangton/monte-carlo-for-western-states),
[High Lonesome](https://github.com/bdlangton/monte-carlo-for-high-lonesome) and
[Bear](https://github.com/bdlangton/monte-carlo-for-bear) simulations.

This only covers the lottery spots. Charity entries are separate from the
veteran and never spots. Board picks come out of the veteran and never spots, and
any unused board picks go back into the lottery. Which division they come from
isn't known ahead of time, so they are assumed to split proportionally to each
division's spots. Since how many get used isn't known either, `main.rb` reports
odds as a range from all board picks used to none used. Your odds of getting
onto the waitlist are not simulated.

## How tickets add up

- Everyone starts with 1 ticket
- Each year you applied and weren't selected doubles all your tickets (2x, 4x, 8x). This resets once you're selected
- +1 for each finish of this race
- +1 for each volunteer year after the first

Veterans and nevers are drawn in separate pools. Each entrant can be selected
only once, so once someone is picked their other tickets are removed.

## Running simulations

You can run simulations by invoking `main.rb` and it'll prompt you for how many
simulations to run. Then it will output the average number of people selected
per group and the odds for each group.

```ruby
ruby main.rb
```

To skip the prompts you can provide some or all of the parameters: year and simulations.

```ruby
ruby main.rb 2027 1000
```

You could also start up `irb` and run it that way:

```ruby
load 'monte_carlo.rb'
mc = MonteCarlo.new(<year>, <num-of-simulations>, board_picks_used: <optional>)
mc.run_simulations
mc.calculate_odds
```

## Entrants

Entrant counts are hardcoded in JSON files in the `years` folder, so make sure
those are updated before running simulations. Each key in `entrants` is
`<division> <tickets>` (division is `veteran` or `never`) and the value is how
many entrants have that many tickets. `veteran_spots` and `never_spots` are the
lottery spots for each division.
