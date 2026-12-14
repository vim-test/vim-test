package mypackage

import (
	"testing"

	"github.com/stretchr/testify/suite"
)

type CalculatorSubtestSuite struct {
	suite.Suite
}

func (calculator *CalculatorSubtestSuite) TestSum() {
	calculator.Equal(5, 2+3)

	calculator.Run("with negative numbers", func() {
		calculator.Equal(-5, -2+-3)
		calculator.Run("including zero", func() {
			calculator.Equal(0, 0+0)
		})
	})
	calculator.Run("with positive numbers", func() {
		calculator.Equal(7, 3+4)
	})

	calculator.Run("with escaped\tspace", func() {
		calculator.Equal(6, 3+3)
	})

	calculator.Run(
		"with split name",
		func() { calculator.Equal(8, 4+4) },
	)

	calculator.Run("with/slash", func() {
		calculator.Equal(9, 4+5)
	})
}

func TestCalculatorSubtestSuite(t *testing.T) {
	suite.Run(t, new(CalculatorSubtestSuite))
}
