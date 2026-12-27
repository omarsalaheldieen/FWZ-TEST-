/// Sort field for the Activations funnel; only the last-picked field and
/// direction apply. [waitQueue] sorts by the live queue count.
enum ActivationSortField { winPoints, waitQueue }

enum ActivationSortDirection { highToLow, lowToHigh }
