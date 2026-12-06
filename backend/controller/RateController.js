const rateController = {
  getRates: async (req, res) => {
    try {
      const response = await fetch(`${process.env.MERALCO_URL}/rates`);
      const result = await response.json();

      if (!result.success) {
        return res
          .status(502)
          .json({ message: "Rates unavailable.", success: false });
      }

      return res.status(200).json({
        success: true,
        date: result.date,
        generationCharge: result.generation_charge,
        rates: result.data.map((r) => ({
          kwh: r.kwh,
          rate: r.rate,
          rateChange: r.rate_change,
          rateChangePercent: r.rate_change_percent,
          trend: r.trend,
        })),
      });
    } catch (error) {
      console.error("Error getting rates:", error);
      return res
        .status(500)
        .json({ message: "Internal server error.", success: false });
    }
  },
};

module.exports = rateController;
