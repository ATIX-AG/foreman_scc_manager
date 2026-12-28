import React from 'react';
import PropTypes from 'prop-types';
import { translate as __ } from 'foremanReact/common/I18n';
import {
  Card,
  CardBody,
  Grid,
  GridItem,
  FormGroup,
  Select,
  SelectList,
  SelectOption,
  MenuToggle,
  Tooltip,
  CardHeader,
  CardTitle,
} from '@patternfly/react-core';
import DateTimeField from './DateTimeField';

const SCCTokenRefreshCard = ({
  interval,
  intervalOptions,
  openInterval,
  refreshDate,
  refreshTime,
  onIntervalChange,
  onIntervalOpenChange,
  onRefreshDateChange,
  onRefreshTimeChange,
}) => (
  <Card ouiaId="scc-token-refresh-card">
    <CardHeader>
      <CardTitle component="h2" className="pf-v6-u-font-size-xl pf-v6-u-mt-0">
        {__('Token Refresh Settings')}
      </CardTitle>
    </CardHeader>
    <CardBody>
      <Grid hasGutter>
        <GridItem sm={6} md={6} lg={6}>
          <FormGroup
            label={
              <Tooltip
                content={__(
                  'The token refresh interval is used to periodically update the SCC authentication tokens of any imported products.'
                )}
              >
                <span>{__('Refresh interval')}</span>
              </Tooltip>
            }
            fieldId="scc-interval"
            ouiaId="scc-interval-form-group"
          >
            <Select
              id="scc-interval"
              isOpen={openInterval}
              selected={interval}
              onSelect={(_, val) => {
                onIntervalChange(String(val));
                onIntervalOpenChange(false);
              }}
              onOpenChange={onIntervalOpenChange}
              ouiaId="scc-interval-select"
              toggle={(ref) => (
                <MenuToggle
                  ref={ref}
                  isExpanded={openInterval}
                  isFullWidth
                  onClick={() => onIntervalOpenChange(!openInterval)}
                  ouiaId="scc-interval-menu-toggle"
                >
                  {interval}
                </MenuToggle>
              )}
            >
              <SelectList ouiaId="scc-interval-select-list">
                {intervalOptions.map((option, i) => (
                  <SelectOption
                    key={i}
                    value={String(option)}
                    ouiaId={`scc-interval-option-${i}`}
                  >
                    {String(option)}
                  </SelectOption>
                ))}
              </SelectList>
            </Select>
          </FormGroup>
        </GridItem>

        <GridItem sm={6} md={6} lg={6}>
          <div className="pf-v6-u-w-100">
            <DateTimeField
              id="scc-refresh-time"
              label={
                <Tooltip
                  content={__(
                    'Specifies the daily time when the SCC authentication token refresh process starts. Set this to a time outside of business hours (e.g., during the night) to minimize disruption.'
                  )}
                >
                  <span>{__('Refresh time')}</span>
                </Tooltip>
              }
              date={refreshDate}
              time={refreshTime}
              onDateChange={onRefreshDateChange}
              onTimeChange={onRefreshTimeChange}
            />
          </div>
        </GridItem>
      </Grid>
    </CardBody>
  </Card>
);

SCCTokenRefreshCard.propTypes = {
  interval: PropTypes.string.isRequired,
  intervalOptions: PropTypes.arrayOf(PropTypes.string).isRequired,
  openInterval: PropTypes.bool.isRequired,
  refreshDate: PropTypes.string.isRequired,
  refreshTime: PropTypes.string.isRequired,
  onIntervalChange: PropTypes.func.isRequired,
  onIntervalOpenChange: PropTypes.func.isRequired,
  onRefreshDateChange: PropTypes.func.isRequired,
  onRefreshTimeChange: PropTypes.func.isRequired,
};

export default SCCTokenRefreshCard;
